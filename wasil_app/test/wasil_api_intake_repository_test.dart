import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:wasil_app/intake_submission.dart';
import 'package:wasil_app/wasil_api_intake_repository.dart';

class _RecordingClient extends http.BaseClient {
  final List<http.BaseRequest> requests = [];
  int uploadStatus = 202;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    if (request.url.path.endsWith('/attachments')) {
      return _response(
        request,
        uploadStatus,
        {'attachment_id': 'att-test-01', 'status': 'accepted_test_only'},
      );
    }
    return _response(request, 202, {
      'intake_id': 'int-test-01',
      'reference_number': 'WST-TEST-001',
      'status': 'received',
      'received_at': '2026-12-21T08:00:00.000Z',
    });
  }

  http.StreamedResponse _response(
    http.BaseRequest request,
    int status,
    Object body,
  ) =>
      http.StreamedResponse(
        Stream.value(utf8.encode(jsonEncode(body))),
        status,
        request: request,
      );
}

IntakeSubmission _anonymousReport() => IntakeSubmission(
      operationType: IntakeOperationType.report,
      anonymous: true,
      projectName: 'مشروع اختبار',
      subject: 'موضوع تجريبي',
      summary: 'ملخص تجريبي',
      governorateId: 'gov-1',
      districtId: 'dist-1',
      subdistrictId: 'sub-1',
      villageId: 'village-1',
      projectNumber: 'P-1',
      attachments: [
        IntakeAttachment(
          name: 'evidence.pdf',
          sizeBytes: 5,
          extension: 'pdf',
          localPath: null,
          bytes: Uint8List.fromList([37, 80, 68, 70, 45]),
        ),
      ],
      idempotencyKey: 'wasil-idempotency-test-0001',
    );

WasilApiIntakeRepository _repository(_RecordingClient client) =>
    WasilApiIntakeRepository(
      config: WasilApiConfig(
        baseUri: Uri.parse('http://127.0.0.1:8787/api/v1/'),
        bearerToken: 'test-token',
        allowInsecureLocalhost: true,
      ),
      client: client,
    );

void main() {
  test('uploads attachment then submits receipt using server attachment ID', () async {
    final client = _RecordingClient();
    final repository = _repository(client);

    final receipt = await repository.submit(_anonymousReport());

    expect(client.requests, hasLength(2));
    expect(client.requests.first, isA<http.MultipartRequest>());
    final upload = client.requests.first as http.MultipartRequest;
    expect(upload.files.single.filename, 'evidence.pdf');
    expect(upload.files.single.contentType.toString(), 'application/pdf');

    final submit = client.requests.last as http.Request;
    expect(submit.headers['idempotency-key'], 'wasil-idempotency-test-0001');
    final payload = jsonDecode(submit.body) as Map<String, dynamic>;
    expect(payload['operationType'], 'report');
    expect(payload['anonymous'], isTrue);
    expect(payload.containsKey('submitter'), isFalse);
    expect(payload.containsKey('submitterRole'), isFalse);
    expect(payload.containsKey('phone'), isFalse);
    expect(payload['attachmentIds'], ['att-test-01']);
    expect(payload['locationIds']['villageId'], 'village-1');

    expect(receipt.intakeId, 'int-test-01');
    expect(receipt.referenceNumber, 'WST-TEST-001');
    expect(receipt.status, IntakeStatus.received);
    expect(receipt.isMock, isFalse);
  });

  test('refuses to send when the selected file has no bytes or readable path', () async {
    final client = _RecordingClient();
    final repository = _repository(client);
    final submission = IntakeSubmission(
      operationType: IntakeOperationType.report,
      anonymous: true,
      projectName: 'مشروع اختبار',
      subject: 'موضوع',
      summary: 'ملخص',
      attachments: const [
        IntakeAttachment(
          name: 'empty.pdf',
          sizeBytes: 10,
          extension: 'pdf',
          localPath: null,
        ),
      ],
    );

    await expectLater(
      repository.submit(submission),
      throwsA(isA<IntakeValidationException>()),
    );
    expect(client.requests, isEmpty);
  });

  test('does not submit intake if the attachment endpoint rejects upload', () async {
    final client = _RecordingClient()..uploadStatus = 415;
    final repository = _repository(client);

    await expectLater(
      repository.submit(_anonymousReport()),
      throwsA(isA<WasilApiException>()),
    );
    expect(client.requests, hasLength(1));
  });

  test('refuses intake submission without server-issued authorization', () async {
    final client = _RecordingClient();
    final repository = WasilApiIntakeRepository(
      config: WasilApiConfig(
        baseUri: Uri.parse('http://127.0.0.1:8787/api/v1/'),
        allowInsecureLocalhost: true,
      ),
      client: client,
    );

    await expectLater(
      repository.submit(_anonymousReport()),
      throwsA(isA<WasilApiException>()),
    );
    expect(client.requests, isEmpty);
  });

  test('rejects non-HTTPS remote API configuration', () {
    expect(
      () => WasilApiConfig(
        baseUri: Uri.parse('http://example.com/api/v1/'),
        bearerToken: 'test-token',
      ),
      throwsArgumentError,
    );
  });
}
