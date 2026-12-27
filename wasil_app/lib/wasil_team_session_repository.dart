import 'dart:convert';

import 'package:http/http.dart' as http;

import 'wasil_api_config.dart';
import 'wasil_api_intake_repository.dart';

/// One currently active server-side project assignment for the signed-in user.
class WasilTeamGrant {
  const WasilTeamGrant({
    required this.grantId,
    required this.roleCode,
    required this.projectId,
    required this.projectName,
    required this.projectStatus,
    this.projectNumber,
    this.validFrom,
    this.validUntil,
  });

  final String grantId;
  final String roleCode;
  final String projectId;
  final String projectName;
  final String projectStatus;
  final String? projectNumber;
  final DateTime? validFrom;
  final DateTime? validUntil;

  factory WasilTeamGrant.fromJson(Map<String, dynamic> json) {
    String requiredText(String key) {
      final value = json[key];
      if (value is! String || value.trim().isEmpty) {
        throw WasilApiException('The team session response is missing $key.');
      }
      return value;
    }

    DateTime? date(String key) {
      final value = json[key];
      if (value == null) return null;
      if (value is! String) {
        throw WasilApiException('The team session response has an invalid $key.');
      }
      return DateTime.tryParse(value) ??
          (throw WasilApiException('The team session response has an invalid $key.'));
    }

    return WasilTeamGrant(
      grantId: requiredText('grant_id'),
      roleCode: requiredText('role_code'),
      projectId: requiredText('project_id'),
      projectName: requiredText('project_name'),
      projectStatus: requiredText('status'),
      projectNumber: json['project_number'] as String?,
      validFrom: date('valid_from'),
      validUntil: date('valid_until'),
    );
  }
}

/// Calls the protected team-session endpoint with a short-lived Neon Auth JWT.
/// The token is supplied at call time and is never persisted by this class.
class WasilTeamSessionRepository {
  WasilTeamSessionRepository({
    required this.config,
    http.Client? client,
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null;

  final WasilApiConfig config;
  final http.Client _client;
  final bool _ownsClient;

  Future<List<WasilTeamGrant>> loadActiveGrants({
    required String accessToken,
  }) async {
    final token = accessToken.trim();
    if (token.isEmpty) {
      throw const WasilApiException('A valid institutional session is required.');
    }

    final uri = config.baseUri.resolve('team/session');
    final response = await _client
        .get(
          uri,
          headers: {
            'accept': 'application/json',
            'authorization': 'Bearer $token',
          },
        )
        .timeout(config.timeout);

    if (response.statusCode != 200) {
      // Do not include the access token or response headers in any error.
      throw WasilApiException.fromResponse(response);
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const WasilApiException('The team session service returned invalid JSON.');
    }

    if (decoded is! Map<String, dynamic> || decoded['authenticated'] != true) {
      throw const WasilApiException('The institutional session could not be verified.');
    }
    final grants = decoded['grants'];
    if (grants is! List) {
      throw const WasilApiException('The team session response has no valid grants list.');
    }

    return grants.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const WasilApiException('The team session response contains an invalid grant.');
      }
      return WasilTeamGrant.fromJson(item);
    }).toList(growable: false);
  }

  void close() {
    if (_ownsClient) _client.close();
  }
}
