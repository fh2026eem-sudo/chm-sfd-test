import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:wasil_app/wasil_api_intake_repository.dart';
import 'package:wasil_app/wasil_reference_repository.dart';

class _ReferenceClient extends http.BaseClient {
  final List<Uri> requested = [];
  final List<Map<String, String>> requestedHeaders = [];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requested.add(request.url);
    requestedHeaders.add(Map<String, String>.from(request.headers));
    Object body;
    if (request.url.path.endsWith('/locations/governorates')) {
      body = [{'id': 'gov-test-01', 'name': 'محافظة اختبارية'}];
    } else if (request.url.path.endsWith('/locations/districts')) {
      body = [{'id': 'dist-test-01', 'name': 'مديرية اختبارية'}];
    } else if (request.url.path.endsWith('/locations/subdistricts')) {
      body = [{'id': 'sub-test-01', 'name': 'عزلة اختبارية'}];
    } else if (request.url.path.endsWith('/locations/villages')) {
      body = [{'id': 'vil-test-01', 'name': 'قرية اختبارية'}];
    } else if (request.url.path.endsWith('/projects')) {
      body = [
        {
          'id': 'prj-test-01',
          'projectNumber': 'TEST-001',
          'name': 'مشروع اصطناعي للاختبار',
          'status': 'active',
          'exactLocationMatch': false,
        },
        {
          'id': 'prj-completed-01',
          'projectNumber': 'TEST-002',
          'name': 'مشروع منجز للاختبار',
          'status': 'completed',
        },
      ];
    } else {
      body = [{'id': 'report', 'name': 'بلاغ'}];
    }
    return http.StreamedResponse(
      Stream.value(utf8.encode(jsonEncode(body))),
      200,
      request: request,
    );
  }
}

void main() {
  test('loads geographic references using parent IDs and scopes projects by full location', () async {
    final client = _ReferenceClient();
    final repository = WasilReferenceRepository(
      config: WasilApiConfig(
        baseUri: Uri.parse('http://127.0.0.1:8787/api/v1/'),
        allowInsecureLocalhost: true,
      ),
      client: client,
    );

    expect((await repository.governorates()).single.id, 'gov-test-01');
    expect(client.requestedHeaders.first['cache-control'], contains('no-store'));
    expect(client.requestedHeaders.first.containsKey('authorization'), isFalse);
    expect((await repository.districts('gov-test-01')).single.id, 'dist-test-01');
    expect((await repository.subdistricts('dist-test-01')).single.id, 'sub-test-01');
    expect((await repository.villages('sub-test-01')).single.id, 'vil-test-01');
    final projects = await repository.projects(
      districtId: 'dist-test-01',
      subdistrictId: 'sub-test-01',
      villageId: 'vil-test-01',
    );

    expect(projects.single.projectNumber, 'TEST-001');
    expect(projects.single.status, 'active');
    expect(projects.single.exactLocationMatch, isFalse);
    expect(client.requested[1].queryParameters['governorateId'], 'gov-test-01');
    expect(client.requested[2].queryParameters['districtId'], 'dist-test-01');
    expect(client.requested[3].queryParameters['subdistrictId'], 'sub-test-01');
    expect(client.requested[4].queryParameters, {
      'districtId': 'dist-test-01',
      'subdistrictId': 'sub-test-01',
      'villageId': 'vil-test-01',
    });
  });
  test('loads operation types and hides completed projects defensively', () async {
    final client = _ReferenceClient();
    final repository = WasilReferenceRepository(
      config: WasilApiConfig(
        baseUri: Uri.parse('http://127.0.0.1:8787/api/v1/'),
        bearerToken: 'test-token',
        allowInsecureLocalhost: true,
      ),
      client: client,
    );

    expect((await repository.operationTypes()).single.id, 'report');
    final projects = await repository.projects(
      districtId: 'dist-test-01',
      subdistrictId: 'sub-test-01',
      villageId: 'vil-test-01',
    );
    expect(projects.map((project) => project.id), ['prj-test-01']);
    expect(client.requested.first.path, '/api/v1/references/operation-types');
  });

}
