import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'intake_submission.dart';

/// Configuration for the isolated Wasil API. [baseUri] must end in /api/v1/
/// (with a trailing slash). Plain HTTP is accepted only when explicitly enabled
/// for localhost test servers.
class WasilApiConfig {
  WasilApiConfig({
    required this.baseUri,
    this.bearerToken = '',
    this.allowInsecureLocalhost = false,
    this.timeout = const Duration(seconds: 30),
  }) {
    final isLocalhost = baseUri.host == 'localhost' ||
        baseUri.host == '127.0.0.1' ||
        baseUri.host == '::1';
    if (baseUri.scheme != 'https' &&
        !(allowInsecureLocalhost && baseUri.scheme == 'http' && isLocalhost)) {
      throw ArgumentError('Wasil API must use HTTPS; HTTP is allowed for localhost tests only.');
    }
    if (!baseUri.path.endsWith('/')) {
      throw ArgumentError('Wasil API baseUri must end with a slash.');
    }
  }

  final Uri baseUri;
  final String bearerToken;
  final bool allowInsecureLocalhost;
  final Duration timeout;
}

/// HTTP implementation for the documented V1 intake contract.
/// It uploads files first and submits only server-issued attachment IDs.
/// The class is deliberately not wired into the production UI.
class WasilApiIntakeRepository implements IntakeRepository {
  WasilApiIntakeRepository({
    required this.config,
    http.Client? client,
    String Function()? idempotencyKeyFactory,
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null,
        _idempotencyKeyFactory = idempotencyKeyFactory ?? _newIdempotencyKey;

  final WasilApiConfig config;
  final http.Client _client;
  final bool _ownsClient;
  final String Function() _idempotencyKeyFactory;

  static String _newIdempotencyKey() {
    final random = Random.secure();
    const alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';
    return List.generate(40, (_) => alphabet[random.nextInt(alphabet.length)]).join();
  }

  @override
  Future<IntakeReceipt> submit(IntakeSubmission submission) async {
    if (config.bearerToken.trim().isEmpty) {
      throw const WasilApiException('Citizen intake submission requires a server-issued short-lived authorization; shared app tokens are forbidden.');
    }
    validateIntakeSubmission(submission);
    final attachmentIds = <String>[];
    for (final attachment in submission.attachments) {
      attachmentIds.add(await _uploadAttachment(attachment));
    }

    final payload = <String, Object?>{
      'operationType': submission.operationType.name,
      'anonymous': submission.anonymous,
      if (!submission.anonymous) ...{
        if (submission.submitterName != null) 'submitterName': submission.submitterName,
        if (submission.gender != null) 'gender': submission.gender,
        if (submission.submitterRole != null) 'submitterRole': submission.submitterRole,
        if (submission.phone != null) 'phone': submission.phone,
        if (submission.extraPhone != null) 'extraPhone': submission.extraPhone,
        if (submission.email != null) 'email': submission.email,
      },
      if (submission.personComplainedAgainst != null)
        'complainedAgainst': submission.personComplainedAgainst,
      if (submission.governorateId != null &&
          submission.districtId != null &&
          submission.subdistrictId != null &&
          submission.villageId != null)
        'locationIds': {
          'governorateId': submission.governorateId,
          'districtId': submission.districtId,
          'subdistrictId': submission.subdistrictId,
          'villageId': submission.villageId,
        },
      if (submission.projectNumber?.isNotEmpty ?? false)
        'projectNumber': submission.projectNumber,
      'projectName': submission.projectName,
      'subject': submission.subject,
      'summary': submission.summary,
      if (submission.additionalDetails?.isNotEmpty ?? false)
        'additionalDetails': submission.additionalDetails,
      'attachmentIds': attachmentIds,
    };

    final key = submission.idempotencyKey?.trim().isNotEmpty == true
        ? submission.idempotencyKey!.trim()
        : _idempotencyKeyFactory();
    final request = http.Request('POST', config.baseUri.resolve('intake/operations'))
      ..headers.addAll(_headers)
      ..headers['content-type'] = 'application/json; charset=utf-8'
      ..headers['idempotency-key'] = key
      ..body = jsonEncode(payload);

    final response = await _send(request);
    if (response.statusCode != 202 && response.statusCode != 200) {
      throw WasilApiException.fromResponse(response);
    }
    final data = _decodeObject(response.body);
    final statusValue = data['status'] as String? ?? 'received';
    return IntakeReceipt(
      intakeId: _requiredString(data, 'intake_id'),
      referenceNumber: _requiredString(data, 'reference_number'),
      status: _parseStatus(statusValue),
      receivedAt: DateTime.parse(_requiredString(data, 'received_at')).toUtc(),
      isMock: false,
    );
  }

  Future<String> _uploadAttachment(IntakeAttachment attachment) async {
    final request = http.MultipartRequest(
      'POST',
      config.baseUri.resolve('intake/attachments'),
    )..headers.addAll(_headers);

    final mediaType = _mediaTypeFor(attachment.extension);
    if (attachment.bytes != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'file',
        attachment.bytes!,
        filename: attachment.name,
        contentType: mediaType,
      ));
    } else if (attachment.localPath != null && attachment.localPath!.isNotEmpty) {
      request.files.add(await http.MultipartFile.fromPath(
        'file',
        attachment.localPath!,
        filename: attachment.name,
        contentType: mediaType,
      ));
    } else {
      throw const IntakeValidationException(
        'Attachment bytes are unavailable; select the file again before submitting.',
      );
    }

    final response = await _send(request);
    if (response.statusCode != 202 &&
        response.statusCode != 200 &&
        response.statusCode != 201) {
      throw WasilApiException.fromResponse(response);
    }
    final data = _decodeObject(response.body);
    final status = data['status'] as String? ?? '';
    // accepted_test_only is the explicit status used by the current mock gateway.
    if (!['uploaded', 'verified', 'accepted_test_only'].contains(status)) {
      throw WasilApiException('Attachment was not accepted by the API (status: $status).');
    }
    return _requiredString(data, 'attachment_id');
  }

  Map<String, String> get _headers => {
        if (config.bearerToken.trim().isNotEmpty)
          'authorization': 'Bearer ${config.bearerToken}',
        'accept': 'application/json',
      };

  Future<http.Response> _send(http.BaseRequest request) async {
    try {
      return await http.Response.fromStream(
        await _client.send(request).timeout(config.timeout),
      ).timeout(config.timeout);
    } on Exception catch (error) {
      throw WasilApiException('Could not reach the Wasil API: $error');
    }
  }

  Map<String, Object?> _decodeObject(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const WasilApiException('The Wasil API returned an invalid response.');
    }
    return decoded;
  }

  String _requiredString(Map<String, Object?> data, String key) {
    final value = data[key];
    if (value is! String || value.isEmpty) {
      throw WasilApiException('The Wasil API response is missing $key.');
    }
    return value;
  }

  IntakeStatus _parseStatus(String value) {
    switch (value) {
      case 'received':
        return IntakeStatus.received;
      case 'under_review':
        return IntakeStatus.underReview;
      case 'returned_for_completion':
        return IntakeStatus.returnedForCompletion;
      case 'rejected':
        return IntakeStatus.rejected;
      case 'promoted':
        return IntakeStatus.promoted;
      default:
        throw WasilApiException('Unknown intake status: $value');
    }
  }

  MediaType _mediaTypeFor(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return MediaType('application', 'pdf');
      case 'png':
        return MediaType('image', 'png');
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');
      case 'doc':
        return MediaType('application', 'msword');
      case 'docx':
        return MediaType(
          'application',
          'vnd.openxmlformats-officedocument.wordprocessingml.document',
        );
      default:
        throw const IntakeValidationException('Unsupported attachment type.');
    }
  }

  void close() {
    if (_ownsClient) _client.close();
  }
}

class WasilApiException implements Exception {
  const WasilApiException(this.message);

  factory WasilApiException.fromResponse(http.Response response) {
    var message = 'Wasil API request failed (HTTP ${response.statusCode}).';
    try {
      final data = jsonDecode(response.body);
      if (data is Map && data['error'] is String) {
        message = '${message} ${data['error']}';
      }
    } on FormatException {
      // Keep the stable HTTP error when the response is not JSON.
    }
    return WasilApiException(message);
  }

  final String message;

  @override
  String toString() => message;
}
