import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import 'wasil_api_intake_repository.dart';

/// Supplies a short-lived institutional access token from an approved
/// authentication flow. Implementations must not persist long-lived secrets.
abstract interface class TeamAccessTokenProvider {
  Future<String?> accessToken();
}

class WasilTeamProjectAccess {
  const WasilTeamProjectAccess({
    required this.projectId,
    required this.projectName,
    required this.projectStatus,
    required this.assignmentExpiresAt,
    required this.permissions,
  });

  final String projectId;
  final String projectName;
  final String projectStatus;
  final DateTime assignmentExpiresAt;
  final Set<String> permissions;

  factory WasilTeamProjectAccess.fromJson(Map<String, dynamic> json) {
    final projectId = json['projectId'];
    final projectName = json['projectName'];
    final projectStatus = json['projectStatus'];
    final assignmentExpiresAt = json['assignmentExpiresAt'];
    final permissions = json['permissions'];
    if (projectId is! String ||
        projectId.isEmpty ||
        projectName is! String ||
        projectName.isEmpty ||
        projectStatus is! String ||
        projectStatus.isEmpty ||
        assignmentExpiresAt is! String ||
        permissions is! List ||
        permissions.any((item) => item is! String)) {
      throw const WasilApiException('Invalid team project access response.');
    }
    return WasilTeamProjectAccess(
      projectId: projectId,
      projectName: projectName,
      projectStatus: projectStatus,
      assignmentExpiresAt: DateTime.parse(assignmentExpiresAt).toUtc(),
      permissions: permissions.cast<String>().toSet(),
    );
  }

  /// A UI guard only. The API must independently enforce every rule.
  bool canSubmit(String formType, {DateTime? now}) {
    final instant = (now ?? DateTime.now()).toUtc();
    final normalizedStatus = projectStatus.trim().toLowerCase();
    return assignmentExpiresAt.isAfter(instant) &&
        normalizedStatus != 'completed' &&
        normalizedStatus != 'done' &&
        normalizedStatus != 'مُنجز' &&
        normalizedStatus != 'تم إنجاز المشروع' &&
        permissions.contains(formType);
  }
}

class WasilTeamSession {
  const WasilTeamSession({
    required this.userId,
    required this.displayName,
    required this.expiresAt,
    required this.projects,
  });

  final String userId;
  final String displayName;
  final DateTime expiresAt;
  final List<WasilTeamProjectAccess> projects;

  factory WasilTeamSession.fromJson(Map<String, dynamic> json) {
    final user = json['user'];
    final expiresAt = json['expiresAt'];
    final projects = json['projects'];
    if (user is! Map<String, dynamic> ||
        user['id'] is! String ||
        (user['id'] as String).isEmpty ||
        user['displayName'] is! String ||
        expiresAt is! String ||
        projects is! List ||
        projects.any((item) => item is! Map<String, dynamic>)) {
      throw const WasilApiException('Invalid team session response.');
    }
    return WasilTeamSession(
      userId: user['id'] as String,
      displayName: user['displayName'] as String,
      expiresAt: DateTime.parse(expiresAt).toUtc(),
      projects: projects
          .cast<Map<String, dynamic>>()
          .map(WasilTeamProjectAccess.fromJson)
          .toList(growable: false),
    );
  }

  bool get isActive => expiresAt.isAfter(DateTime.now().toUtc());
}

class WasilTeamSubmissionReceipt {
  const WasilTeamSubmissionReceipt({
    required this.submissionId,
    required this.receiptNumber,
    required this.status,
    required this.receivedAt,
  });

  final String submissionId;
  final String receiptNumber;
  final String status;
  final DateTime receivedAt;

  factory WasilTeamSubmissionReceipt.fromJson(Map<String, dynamic> json) {
    final submissionId = json['submissionId'];
    final receiptNumber = json['receiptNumber'];
    final status = json['status'];
    final receivedAt = json['receivedAt'];
    if (submissionId is! String ||
        submissionId.isEmpty ||
        receiptNumber is! String ||
        receiptNumber.isEmpty ||
        status != 'received' ||
        receivedAt is! String) {
      throw const WasilApiException('Invalid team submission receipt.');
    }
    return WasilTeamSubmissionReceipt(
      submissionId: submissionId,
      receiptNumber: receiptNumber,
      status: status as String,
      receivedAt: DateTime.parse(receivedAt).toUtc(),
    );
  }
}

/// Client for the documented team contract. It is intentionally not wired to
/// the mobile UI until an institutional identity provider and API are approved.
/// Authorization decisions remain server-side; local checks only improve UX.
class WasilTeamRepository {
  WasilTeamRepository({
    required this.baseUri,
    required this.tokenProvider,
    http.Client? client,
    this.timeout = const Duration(seconds: 20),
    this.allowInsecureLocalhost = false,
    String Function()? idempotencyKeyFactory,
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null,
        _idempotencyKeyFactory =
            idempotencyKeyFactory ?? _newIdempotencyKey {
    final isLocalhost = baseUri.host == 'localhost' ||
        baseUri.host == '127.0.0.1' ||
        baseUri.host == '::1';
    if (baseUri.scheme != 'https' &&
        !(allowInsecureLocalhost && baseUri.scheme == 'http' && isLocalhost)) {
      throw ArgumentError('Team API must use HTTPS.');
    }
    if (!baseUri.path.endsWith('/')) {
      throw ArgumentError('Team API baseUri must end with a slash.');
    }
  }

  final Uri baseUri;
  final TeamAccessTokenProvider tokenProvider;
  final http.Client _client;
  final bool _ownsClient;
  final Duration timeout;
  final bool allowInsecureLocalhost;
  final String Function() _idempotencyKeyFactory;

  static String _newIdempotencyKey() {
    final random = Random.secure();
    const alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';
    return List.generate(40, (_) => alphabet[random.nextInt(alphabet.length)])
        .join();
  }

  Future<WasilTeamSession> getSession() async {
    final response = await _request('GET', 'team/session');
    _expectStatus(response, const {200});
    return WasilTeamSession.fromJson(_decodeObject(response.body));
  }

  Future<WasilTeamSession> refreshSession() async {
    final response = await _request('POST', 'team/session/refresh');
    _expectStatus(response, const {200});
    return WasilTeamSession.fromJson(_decodeObject(response.body));
  }

  Future<void> revokeSession() async {
    final response = await _request('POST', 'team/session/revoke');
    _expectStatus(response, const {200, 204});
  }

  Future<WasilTeamSubmissionReceipt> submitActivity({
    required WasilTeamSession session,
    required String projectId,
    required String formType,
    required int schemaVersion,
    required Map<String, Object?> formData,
    required List<String> attachmentIds,
    String? idempotencyKey,
  }) async {
    if (!session.isActive) {
      throw const WasilApiException('Team session has expired.');
    }
    final project = session.projects.where((item) => item.projectId == projectId);
    if (project.length != 1 ||
        !project.single.canSubmit(formType) ||
        attachmentIds.isEmpty ||
        schemaVersion < 1) {
      throw const WasilApiException(
        'The selected team activity is not available for this session.',
      );
    }

    final key = idempotencyKey?.trim().isNotEmpty == true
        ? idempotencyKey!.trim()
        : _idempotencyKeyFactory();
    final response = await _request(
      'POST',
      'team/submissions',
      body: {
        'projectId': projectId,
        'formType': formType,
        'schemaVersion': schemaVersion,
        'formData': formData,
        'attachmentIds': attachmentIds,
      },
      idempotencyKey: key,
    );
    _expectStatus(response, const {200, 202});
    return WasilTeamSubmissionReceipt.fromJson(_decodeObject(response.body));
  }

  Future<http.Response> _request(
    String method,
    String path, {
    Map<String, Object?>? body,
    String? idempotencyKey,
  }) async {
    final token = await tokenProvider.accessToken();
    if (token == null || token.trim().isEmpty) {
      throw const WasilApiException('Institutional team authentication is unavailable.');
    }
    final request = http.Request(method, baseUri.resolve(path))
      ..headers.addAll({
        'authorization': 'Bearer ${token.trim()}',
        'accept': 'application/json',
      });
    if (body != null) {
      request.headers['content-type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }
    if (idempotencyKey != null) {
      request.headers['idempotency-key'] = idempotencyKey;
    }
    try {
      return await http.Response.fromStream(
        await _client.send(request).timeout(timeout),
      ).timeout(timeout);
    } on Exception catch (error) {
      throw WasilApiException('Could not reach the team API: \$error');
    }
  }

  Map<String, dynamic> _decodeObject(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const WasilApiException('The team API returned an invalid response.');
    }
    return decoded;
  }

  void _expectStatus(http.Response response, Set<int> allowed) {
    if (!allowed.contains(response.statusCode)) {
      throw WasilApiException.fromResponse(response);
    }
  }

  void close() {
    if (_ownsClient) _client.close();
  }
}
