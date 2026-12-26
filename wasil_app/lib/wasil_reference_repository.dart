import 'dart:convert';

import 'package:http/http.dart' as http;

import 'wasil_api_config.dart';
import 'wasil_api_intake_repository.dart';

class WasilReferenceItem {
  const WasilReferenceItem({required this.id, required this.name});

  final String id;
  final String name;

  factory WasilReferenceItem.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    if (id is! String || id.isEmpty || name is! String || name.isEmpty) {
      throw const WasilApiException('A reference item is missing its ID or name.');
    }
    return WasilReferenceItem(id: id, name: name);
  }
}

class WasilProjectReference {
  const WasilProjectReference({
    required this.id,
    required this.name,
    required this.projectNumber,
    required this.status,
    required this.exactLocationMatch,
  });

  final String id;
  final String name;
  final String? projectNumber;
  final String status;
  final bool exactLocationMatch;

  factory WasilProjectReference.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final status = json['status'];
    if (id is! String || id.isEmpty || name is! String || name.isEmpty ||
        status is! String || status.isEmpty) {
      throw const WasilApiException('A project reference is missing required fields.');
    }
    return WasilProjectReference(
      id: id,
      name: name,
      projectNumber: json['projectNumber'] as String?,
      status: status,
      exactLocationMatch: json['exactLocationMatch'] == true,
    );
  }
}

/// Reads only the centrally curated reference values exposed by the Wasil API.
/// It never fabricates localities or projects when the service is unavailable.
class WasilReferenceRepository {
  WasilReferenceRepository({
    required this.config,
    http.Client? client,
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null;

  final WasilApiConfig config;
  final http.Client _client;
  final bool _ownsClient;

  Future<List<WasilReferenceItem>> operationTypes() =>
      _getItems('references/operation-types');

  Future<List<WasilReferenceItem>> governorates() =>
      _getItems('locations/governorates');

  Future<List<WasilReferenceItem>> districts(String governorateId) =>
      _getItems('locations/districts', {'governorateId': governorateId});

  Future<List<WasilReferenceItem>> subdistricts(String districtId) =>
      _getItems('locations/subdistricts', {'districtId': districtId});

  Future<List<WasilReferenceItem>> villages(String subdistrictId) =>
      _getItems('locations/villages', {'subdistrictId': subdistrictId});

  Future<List<WasilProjectReference>> projects({
    required String districtId,
    required String subdistrictId,
    required String villageId,
  }) async {
    final uri = config.baseUri.resolve('projects').replace(queryParameters: {
      'districtId': districtId,
      'subdistrictId': subdistrictId,
      'villageId': villageId,
    });
    final decoded = await _get(uri);
    if (decoded is! List) {
      throw const WasilApiException('The projects endpoint returned an invalid list.');
    }
    final projects = decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const WasilApiException('The projects endpoint returned an invalid item.');
      }
      return WasilProjectReference.fromJson(item);
    });
    // Defensive UI filtering; the API remains responsible for authoritative
    // lifecycle and geographic validation at read and submission time.
    return projects.where((project) {
      final normalized = project.status.trim().toLowerCase();
      return normalized != 'completed' &&
          normalized != 'منجز' &&
          normalized != 'مُنجز';
    }).toList(growable: false);
  }

  Future<List<WasilReferenceItem>> _getItems(
    String path, [
    Map<String, String>? query,
  ]) async {
    final uri = config.baseUri.resolve(path).replace(queryParameters: query);
    final decoded = await _get(uri);
    if (decoded is! List) {
      throw const WasilApiException('A reference endpoint returned an invalid list.');
    }
    return decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const WasilApiException('A reference endpoint returned an invalid item.');
      }
      return WasilReferenceItem.fromJson(item);
    }).toList(growable: false);
  }

  Future<Object?> _get(Uri uri) async {
    try {
      final response = await _client.get(uri, headers: {
        if (config.bearerToken.trim().isNotEmpty)
          'authorization': 'Bearer ${config.bearerToken}',
        'accept': 'application/json',
        'cache-control': 'no-cache, no-store, max-age=0',
        'pragma': 'no-cache',
      }).timeout(config.timeout);
      if (response.statusCode != 200) {
        throw WasilApiException.fromResponse(response);
      }
      return jsonDecode(response.body);
    } on WasilApiException {
      rethrow;
    } on Exception catch (error) {
      throw WasilApiException('Could not load reference data: $error');
    }
  }

  void close() {
    if (_ownsClient) _client.close();
  }
}
