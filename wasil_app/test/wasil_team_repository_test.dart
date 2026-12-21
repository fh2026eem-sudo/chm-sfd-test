import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:wasil_app/wasil_api_intake_repository.dart';
import 'package:wasil_app/wasil_team_repository.dart';

class _TokenProvider implements TeamAccessTokenProvider {
  _TokenProvider(this.token);
  final String? token;

  @override
  Future<String?> accessToken() async => token;
}

class _TeamClient extends http.BaseClient {
  final List<http.BaseRequest> requests = [];
  String responsePath = '';

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    responsePath = request.url.path;
    final body = request.url.path.endsWith('/team/submissions')
        ? {
            'submissionId': 'team-sub-1',
            'receiptNumber': 'WST-TEAM-001',
            'status': 'received',
            'receivedAt': '2026-12-21T09:00:00.000Z',
          }
        : _sessionJson();
    final status = request.url.path.endsWith('/team/session/revoke') ? 204 : 200;
    return http.StreamedResponse(
      Stream.value(utf8.encode(status == 204 ? '' : jsonEncode(body))),
      status,
      request: request,
    );
  }
}

Map<String, dynamic> _sessionJson({
  String projectStatus = 'under_execution',
  String assignmentExpiresAt = '2030-12-31T23:59:59.000Z',
  String sessionExpiresAt = '2030-12-31T23:59:59.000Z',
}) =>
    {
      'user': {'id': 'user-1', 'displayName': 'Team Member'},
      'expiresAt': sessionExpiresAt,
      'projects': [
        {
          'projectId': 'project-1',
          'projectName': 'Test Project',
          'projectStatus': projectStatus,
          'assignmentExpiresAt': assignmentExpiresAt,
          'permissions': ['awareness', 'field-management'],
        },
      ],
    };

WasilTeamRepository _repository(
  _TeamClient client, {
  String? token = 'short-lived-test-token',
}) =>
    WasilTeamRepository(
      baseUri: Uri.parse('https://test.example/api/v1/'),
      tokenProvider: _TokenProvider(token),
      client: client,
      idempotencyKeyFactory: () => 'team-idempotency-key-001',
    );

void main() {
  test('loads only server-provided team projects using an ephemeral bearer token', () async {
    final client = _TeamClient();
    final repository = _repository(client);

    final session = await repository.getSession();

    expect(session.userId, 'user-1');
    expect(session.projects.single.projectId, 'project-1');
    expect(session.projects.single.canSubmit(
      'awareness',
      now: DateTime.utc(2026, 12, 21),
    ), isTrue);
    expect(client.requests.single.headers['authorization'],
        'Bearer short-lived-test-token');
    expect(client.requests.single.url.path, '/api/v1/team/session');
  });

  test('submits an authorized activity with idempotency key and receipt', () async {
    final client = _TeamClient();
    final repository = _repository(client);
    final session = WasilTeamSession.fromJson(_sessionJson());

    final receipt = await repository.submitActivity(
      session: session,
      projectId: 'project-1',
      formType: 'awareness',
      schemaVersion: 1,
      formData: {'activityDate': '2026-12-21'},
      attachmentIds: ['att-1'],
    );

    final request = client.requests.single as http.Request;
    expect(request.url.path, '/api/v1/team/submissions');
    expect(request.headers['idempotency-key'], 'team-idempotency-key-001');
    final payload = jsonDecode(request.body) as Map<String, dynamic>;
    expect(payload['projectId'], 'project-1');
    expect(payload['formType'], 'awareness');
    expect(payload['attachmentIds'], ['att-1']);
    expect(receipt.status, 'received');
    expect(receipt.receiptNumber, 'WST-TEAM-001');
  });

  test('blocks completed projects and expired assignments before network call', () async {
    final client = _TeamClient();
    final repository = _repository(client);
    final completed = WasilTeamSession.fromJson(
      _sessionJson(projectStatus: 'تم إنجاز المشروع'),
    );

    await expectLater(
      repository.submitActivity(
        session: completed,
        projectId: 'project-1',
        formType: 'awareness',
        schemaVersion: 1,
        formData: const {},
        attachmentIds: const ['att-1'],
      ),
      throwsA(isA<WasilApiException>()),
    );

    final expiredAssignment = WasilTeamSession.fromJson(
      _sessionJson(assignmentExpiresAt: '2025-01-01T00:00:00.000Z'),
    );
    await expectLater(
      repository.submitActivity(
        session: expiredAssignment,
        projectId: 'project-1',
        formType: 'awareness',
        schemaVersion: 1,
        formData: const {},
        attachmentIds: const ['att-1'],
      ),
      throwsA(isA<WasilApiException>()),
    );
    expect(client.requests, isEmpty);
  });

  test('blocks unassigned projects, unauthorized forms and missing attachments', () async {
    final client = _TeamClient();
    final repository = _repository(client);
    final session = WasilTeamSession.fromJson(_sessionJson());

    Future<void> attempt({
      required String projectId,
      required String formType,
      required List<String> attachmentIds,
    }) async {
      await expectLater(
        repository.submitActivity(
          session: session,
          projectId: projectId,
          formType: formType,
          schemaVersion: 1,
          formData: const {},
          attachmentIds: attachmentIds,
        ),
        throwsA(isA<WasilApiException>()),
      );
    }

    await attempt(
      projectId: 'not-assigned',
      formType: 'awareness',
      attachmentIds: const ['att-1'],
    );
    await attempt(
      projectId: 'project-1',
      formType: 'inventory-request',
      attachmentIds: const ['att-1'],
    );
    await attempt(
      projectId: 'project-1',
      formType: 'awareness',
      attachmentIds: const [],
    );
    expect(client.requests, isEmpty);
  });

  test('fails closed when institutional identity token is unavailable', () async {
    final client = _TeamClient();
    final repository = _repository(client, token: null);

    await expectLater(
      repository.getSession(),
      throwsA(isA<WasilApiException>()),
    );
    expect(client.requests, isEmpty);
  });

  test('refreshes and revokes the current session through documented endpoints', () async {
    final client = _TeamClient();
    final repository = _repository(client);

    await repository.refreshSession();
    await repository.revokeSession();

    expect(
      client.requests.map((request) => request.url.path).toList(),
      ['/api/v1/team/session/refresh', '/api/v1/team/session/revoke'],
    );
  });
}
