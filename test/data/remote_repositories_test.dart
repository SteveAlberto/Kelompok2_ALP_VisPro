import 'dart:convert';

import 'package:c_metric/data/repositories/remote_auth_repository.dart';
import 'package:c_metric/data/repositories/remote_dashboard_repository.dart';
import 'package:c_metric/data/repositories/remote_emission_repository.dart';
import 'package:c_metric/data/repositories/remote_profile_repository.dart';
import 'package:c_metric/data/services/api_client.dart';
import 'package:c_metric/data/services/storage_service.dart';
import 'package:c_metric/domain/models/auth_session.dart';
import 'package:c_metric/domain/models/company_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late StorageService storageService;
  late List<http.Request> requests;

  void assertStandardHeaders(
    http.Request request, {
    required bool expectsAuth,
    required bool expectsJsonBody,
  }) {
    expect(request.headers['api_key'], 'c-metric-test-key');
    if (expectsAuth) {
      expect(request.headers['auth_key'], 'auth_token_2026');
    } else {
      expect(request.headers.containsKey('auth_key'), isFalse);
    }
    if (expectsJsonBody) {
      expect(request.headers['Content-Type'], 'application/json');
    } else {
      expect(request.headers.containsKey('Content-Type'), isFalse);
    }
    expect(request.url.path.endsWith('/'), isTrue);
  }

  ApiClient buildClient(
    Future<http.Response> Function(http.Request request) handler,
  ) {
    final mockHttp = MockClient((request) async {
      requests.add(request);
      return handler(request);
    });
    return ApiClient(
      baseUrl: 'http://10.0.2.2:8000/',
      apiKey: 'c-metric-test-key',
      storageService: storageService,
      httpClient: mockHttp,
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    storageService = StorageService();
    requests = <http.Request>[];
  });

  group('Method 1-5: RemoteAuthRepository & RemoteProfileRepository', () {
    test('Method 1-3: register, login, and logout follow API contract', () async {
      final client = buildClient((request) async {
        if (request.url.path == '/api/register/') {
          return http.Response(
            jsonEncode({'message': 'Registration successful.'}),
            201,
          );
        }
        if (request.url.path == '/api/login/') {
          return http.Response(
            jsonEncode({
              'auth_key': 'auth_token_2026',
              'company_name': 'PT Nusantara',
              'profile_completed': false,
            }),
            200,
          );
        }
        if (request.url.path == '/api/logout/') {
          return http.Response(
            jsonEncode({'message': 'Logout successful. Auth key revoked.'}),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final repo = RemoteAuthRepository(
        apiClient: client,
        storageService: storageService,
      );

      final regResult = await repo.register(
        companyName: 'PT Nusantara',
        industrySector: 'Industri Kimia',
        nib: '1234567890123',
        companyAddress: 'Jl. Industri No. 1',
        postalCode: '17530',
        email: 'Demo@Nusantara.co.id',
        password: 'Password1',
        passwordConfirm: 'Password1',
      );
      expect(regResult.isSuccess, isTrue);
      assertStandardHeaders(
        requests[0],
        expectsAuth: false,
        expectsJsonBody: true,
      );
      final regBody = jsonDecode(requests[0].body) as Map<String, dynamic>;
      expect(regBody['email'], 'demo@nusantara.co.id');
      expect(regBody['nib'], '1234567890123');
      expect(regBody['postal_code'], '17530');

      final loginResult = await repo.login(
        email: 'Demo@Nusantara.co.id',
        password: 'Password1',
      );
      expect(loginResult.isSuccess, isTrue);
      expect(loginResult.data!.authKey, 'auth_token_2026');
      expect(loginResult.data!.profileCompleted, isFalse);
      assertStandardHeaders(
        requests[1],
        expectsAuth: false,
        expectsJsonBody: true,
      );
      expect(await storageService.loadAuthKey(), 'auth_token_2026');

      final logoutResult = await repo.logout();
      expect(logoutResult.isSuccess, isTrue);
      assertStandardHeaders(
        requests[2],
        expectsAuth: true,
        expectsJsonBody: true,
      );
      expect(await storageService.loadSession(), isNull);
    });

    test('Method 4-5: getProfile & saveProfile handle nullable fields without pic_name', () async {
      await storageService.saveSession(
        const AuthSession(
          authKey: 'auth_token_2026',
          companyName: 'PT Nusantara',
          profileCompleted: false,
        ),
      );

      var getCount = 0;
      final client = buildClient((request) async {
        if (request.method == 'GET' && request.url.path == '/api/profile/') {
          getCount += 1;
          if (getCount == 1) {
            return http.Response(
              jsonEncode({
                'company_name': 'PT Nusantara',
                'industry_sector': 'Industri Kimia',
                'email': 'demo@c-metric.example',
                'nib': '1234567890123',
                'company_address': 'Jl. Industri Raya No. 12',
                'postal_code': '17530',
                'environmental_doc': null,
                'province': null,
                'industrial_area': null,
                'active_facilities': null,
                'annual_capacity_ton': null,
                'employee_count': null,
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode({
              'company_name': 'PT Nusantara',
              'industry_sector': 'Industri Kimia',
              'email': 'demo@c-metric.example',
              'nib': '1234567890123',
              'company_address': 'Jl. Industri Raya No. 12',
              'postal_code': '17530',
              'environmental_doc': 'AMDAL',
              'province': 'Jawa Barat',
              'industrial_area': 'Kawasan Industri Cikarang',
              'active_facilities': 2,
              'annual_capacity_ton': 15000,
              'employee_count': 300,
            }),
            200,
          );
        }
        if (request.method == 'POST' && request.url.path == '/api/profile/') {
          return http.Response(
            jsonEncode({'message': 'Profile saved.'}),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final repo = RemoteProfileRepository(
        apiClient: client,
        storageService: storageService,
      );

      final incompleteRes = await repo.getProfile();
      expect(incompleteRes.isSuccess, isTrue);
      expect(incompleteRes.data!.nib, '1234567890123');
      expect(incompleteRes.data!.postalCode, '17530');
      expect(incompleteRes.data!.environmentalDoc, isNull);
      expect(incompleteRes.data!.activeFacilities, isNull);
      expect(incompleteRes.data!.annualCapacityTon, isNull);
      expect(incompleteRes.data!.employeeCount, isNull);
      assertStandardHeaders(
        requests[0],
        expectsAuth: true,
        expectsJsonBody: false,
      );

      final saveRes = await repo.saveProfile(
        const CompanyProfile(
          companyName: 'PT Nusantara',
          industrySector: 'Industri Kimia',
          nib: '1234567890123',
          companyAddress: 'Jl. Industri Raya No. 12',
          postalCode: '17530',
          email: 'demo@c-metric.example',
          environmentalDoc: 'AMDAL',
          province: 'Jawa Barat',
          industrialArea: 'Kawasan Industri Cikarang',
        ),
      );
      expect(saveRes.isSuccess, isTrue);
      assertStandardHeaders(
        requests[1],
        expectsAuth: true,
        expectsJsonBody: true,
      );
      final saveBody = jsonDecode(requests[1].body) as Map<String, dynamic>;
      expect(saveBody.containsKey('pic_name'), isFalse);
      expect(saveBody['environmental_doc'], 'AMDAL');
      expect(await storageService.isProfileCompleted(), isTrue);

      final completeRes = await repo.getProfile();
      expect(completeRes.isSuccess, isTrue);
      expect(completeRes.data!.activeFacilities, 2);
      expect(completeRes.data!.annualCapacityTon, 15000.0);
      expect(completeRes.data!.employeeCount, 300);
    });
  });

  group('Method 6-14: RemoteEmissionRepository', () {
    setUp(() async {
      await storageService.saveSession(
        const AuthSession(
          authKey: 'auth_token_2026',
          companyName: 'PT Nusantara',
          profileCompleted: true,
        ),
      );
    });

    test('Method 6-9: categories, cache, factors, summary, and set status', () async {
      final client = buildClient((request) async {
        if (request.url.path == '/api/categories/') {
          final scope = request.url.queryParameters['scope'];
          if (scope == '2') {
            return http.Response(
              jsonEncode({
                'categories': [
                  {
                    'category_id': 6,
                    'scope': 2,
                    'code': 'listrik_kantor',
                    'name': 'Listrik Kantor',
                    'supports_estimate': false,
                  },
                ],
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode({
              'categories': [
                {
                  'category_id': 1,
                  'scope': 1,
                  'code': 'kendaraan_operasional',
                  'name': 'Kendaraan Operasional',
                  'supports_estimate': true,
                },
                {
                  'category_id': 6,
                  'scope': 2,
                  'code': 'listrik_kantor',
                  'name': 'Listrik Kantor',
                  'supports_estimate': false,
                },
              ],
            }),
            200,
          );
        }
        if (request.url.path == '/api/factors/') {
          return http.Response(
            jsonEncode({
              'factors': [
                {
                  'factor_id': 31,
                  'category_id': 11,
                  'name': 'Bahan Baku Plastik PP',
                  'unit': 'ton',
                  'factor': 1850,
                  'source': 'DEFRA',
                },
              ],
              'version': '1',
            }),
            200,
          );
        }
        if (request.url.path == '/api/categories/summary/') {
          return http.Response(
            jsonEncode({
              'year': 2026,
              'progress': {
                'scope1': {'done': 1, 'total': 5},
                'scope2': {'done': 0, 'total': 5},
                'scope3': {'done': 0, 'total': 5},
              },
              'categories': [
                {
                  'category_id': 1,
                  'scope': 1,
                  'name': 'Kendaraan Operasional',
                  'status': 'recorded',
                  'items_count': 1,
                  'co2e_ton': 3,
                },
              ],
            }),
            200,
          );
        }
        if (request.method == 'PATCH' &&
            request.url.path == '/api/categories/1/status/') {
          return http.Response(
            jsonEncode({
              'message': 'Category status updated.',
              'category_id': 1,
              'year': 2026,
              'status': 'recorded',
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final repo = RemoteEmissionRepository(
        apiClient: client,
        storageService: storageService,
      );

      final scope2Uncached = await repo.getCategories(scope: '2');
      expect(scope2Uncached.isSuccess, isTrue);
      expect(scope2Uncached.data, hasLength(1));
      expect(requests[0].url.queryParameters['scope'], '2');
      assertStandardHeaders(
        requests[0],
        expectsAuth: true,
        expectsJsonBody: false,
      );

      final allCats = await repo.getCategories();
      expect(allCats.isSuccess, isTrue);
      expect(allCats.data, hasLength(2));
      expect(requests[1].url.queryParameters['scope'], 'all');

      final cachedAll = await repo.getCategories();
      final cachedScope1 = await repo.getCategories(scope: '1');
      expect(cachedAll.data, hasLength(2));
      expect(cachedScope1.data, hasLength(1));
      expect(requests, hasLength(2));

      final factorsRes = await repo.getFactors(categoryId: 11);
      expect(factorsRes.isSuccess, isTrue);
      expect(factorsRes.data!.first.factor, 1850.0);
      expect(requests[2].url.queryParameters['category_id'], '11');
      assertStandardHeaders(
        requests[2],
        expectsAuth: true,
        expectsJsonBody: false,
      );

      final summaryRes = await repo.getCategorySummary(year: 2026);
      expect(summaryRes.isSuccess, isTrue);
      expect(summaryRes.data!.scope1.done, 1);
      expect(summaryRes.data!.categories.first.co2eTon, 3.0);
      expect(requests[3].url.queryParameters['year'], '2026');
      assertStandardHeaders(
        requests[3],
        expectsAuth: true,
        expectsJsonBody: false,
      );

      final statusRes = await repo.setCategoryStatus(
        categoryId: 1,
        year: 2026,
        status: 'recorded',
      );
      expect(statusRes.isSuccess, isTrue);
      assertStandardHeaders(
        requests[4],
        expectsAuth: true,
        expectsJsonBody: true,
      );
    });

    test('Method 10-14: list, estimate, create, patch without category_id, and delete', () async {
      final client = buildClient((request) async {
        if (request.method == 'GET' && request.url.path == '/api/items/') {
          return http.Response(
            jsonEncode({
              'year': 2026,
              'total_co2e_ton': 3,
              'items': [
                {
                  'item_id': 101,
                  'category_id': 1,
                  'scope': 1,
                  'name': 'Mobil dinas',
                  'calculation_method': 'actual',
                  'factor_id': 1,
                  'factor_name': 'Bensin',
                  'unit': 'liter',
                  'quantity': 1200,
                  'period_start': '2026-01',
                  'period_end': '2026-12',
                  'data_source': null,
                  'details': null,
                  'co2e_ton': 2.77,
                },
              ],
            }),
            200,
          );
        }
        if (request.method == 'POST' &&
            request.url.path == '/api/items/estimate/') {
          return http.Response(
            jsonEncode({
              'quantity': 1200,
              'unit': 'liter',
              'factor': 2.31,
              'co2e_ton': 2.77,
            }),
            200,
          );
        }
        if (request.method == 'POST' && request.url.path == '/api/items/') {
          return http.Response(
            jsonEncode({
              'message': 'Item added.',
              'item': {
                'item_id': 101,
                'category_id': 1,
                'scope': 1,
                'name': 'Mobil dinas',
                'calculation_method': 'actual',
                'factor_id': 1,
                'factor_name': 'Bensin',
                'unit': 'liter',
                'quantity': 1200,
                'period_start': '2026-01',
                'period_end': '2026-12',
                'data_source': null,
                'details': {},
                'co2e_ton': 2.77,
              },
              'category_status': 'draft',
              'category_co2e_ton': 2.77,
            }),
            201,
          );
        }
        if (request.method == 'PATCH' && request.url.path == '/api/items/101/') {
          return http.Response(
            jsonEncode({
              'message': 'Item updated.',
              'item': {
                'item_id': 101,
                'category_id': 1,
                'scope': 1,
                'name': 'Mobil dinas updated',
                'calculation_method': 'actual',
                'factor_id': 1,
                'factor_name': 'Bensin',
                'unit': 'liter',
                'quantity': 1385,
                'period_start': '2026-01',
                'period_end': '2026-12',
                'data_source': null,
                'details': {},
                'co2e_ton': 3.2,
              },
              'category_status': 'draft',
              'category_co2e_ton': 3.2,
            }),
            200,
          );
        }
        if (request.method == 'DELETE' &&
            request.url.path == '/api/items/101/') {
          return http.Response(
            jsonEncode({
              'message': 'Item deleted.',
              'category_status': 'not_started',
              'category_co2e_ton': 0,
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final repo = RemoteEmissionRepository(
        apiClient: client,
        storageService: storageService,
      );

      final listRes = await repo.getItems(year: 2026, categoryId: 1);
      expect(listRes.isSuccess, isTrue);
      expect(listRes.data!.totalCo2eTon, 3.0);
      expect(listRes.data!.items.first.details, isEmpty);
      expect(listRes.data!.items.first.dataSource, isNull);
      assertStandardHeaders(
        requests[0],
        expectsAuth: true,
        expectsJsonBody: false,
      );

      final estRes = await repo.estimateItem(
        categoryId: 1,
        calculationMethod: 'actual',
        factorId: 1,
        quantity: 1200,
      );
      expect(estRes.isSuccess, isTrue);
      expect(estRes.data!.quantity, 1200.0);
      expect(estRes.data!.co2eTon, 2.77);
      assertStandardHeaders(
        requests[1],
        expectsAuth: true,
        expectsJsonBody: true,
      );

      final createRes = await repo.createItem(
        categoryId: 1,
        name: 'Mobil dinas',
        calculationMethod: 'actual',
        factorId: 1,
        quantity: 1200,
        periodStart: '2026-01',
        periodEnd: '2026-12',
        dataSource: '',
      );
      expect(createRes.isSuccess, isTrue);
      expect(createRes.data!.categoryStatus, 'draft');
      assertStandardHeaders(
        requests[2],
        expectsAuth: true,
        expectsJsonBody: true,
      );
      final createBody = jsonDecode(requests[2].body) as Map<String, dynamic>;
      expect(createBody['data_source'], isNull);

      final updateRes = await repo.updateItem(
        itemId: 101,
        name: 'Mobil dinas updated',
        quantity: 1385,
      );
      expect(updateRes.isSuccess, isTrue);
      expect(updateRes.data!.categoryCo2eTon, 3.2);
      assertStandardHeaders(
        requests[3],
        expectsAuth: true,
        expectsJsonBody: true,
      );
      final patchBody = jsonDecode(requests[3].body) as Map<String, dynamic>;
      expect(patchBody.containsKey('category_id'), isFalse);
      expect(patchBody.keys, unorderedEquals(['name', 'quantity']));

      final deleteRes = await repo.deleteItem(itemId: 101);
      expect(deleteRes.isSuccess, isTrue);
      expect(deleteRes.data!.categoryStatus, 'not_started');
      expect(deleteRes.data!.categoryCo2eTon, 0.0);
      assertStandardHeaders(
        requests[4],
        expectsAuth: true,
        expectsJsonBody: false,
      );
    });
  });

  group('Method 15-16: RemoteDashboardRepository', () {
    setUp(() async {
      await storageService.saveSession(
        const AuthSession(
          authKey: 'auth_token_2026',
          companyName: 'PT Nusantara',
          profileCompleted: true,
        ),
      );
    });

    test('Method 15: parses dashboard with null change and integer/double numbers', () async {
      final client = buildClient((request) async {
        expect(request.url.path, '/api/dashboard/');
        expect(request.url.queryParameters['year'], '2026');
        return http.Response(
          jsonEncode({
            'year': 2026,
            'total_co2e_ton': 100,
            'change_vs_previous_year_percent': null,
            'scopes': [
              {'scope': 1, 'co2e_ton': 40, 'share_percent': 40},
              {'scope': 2, 'co2e_ton': 60, 'share_percent': 60},
              {'scope': 3, 'co2e_ton': 0, 'share_percent': 0},
            ],
            'monthly_trend': [
              {
                'month': '2026-01',
                'scope1': 10,
                'scope2': 5,
                'scope3': 0,
                'total': 15,
              },
            ],
            'top_sources': [],
          }),
          200,
        );
      });

      final repo = RemoteDashboardRepository(apiClient: client);
      final res = await repo.getDashboard(year: 2026);
      expect(res.isSuccess, isTrue);
      expect(res.data!.totalCo2eTon, 100.0);
      expect(res.data!.changeVsPreviousYearPercent, isNull);
      expect(res.data!.monthlyTrend.first.total, 15.0);
      expect(res.data!.topSources, isEmpty);
      assertStandardHeaders(
        requests[0],
        expectsAuth: true,
        expectsJsonBody: false,
      );
    });

    test('Method 16: parses recommendations with optional status and potential_reduction_ton', () async {
      final client = buildClient((request) async {
        expect(request.url.path, '/api/recommendations/');
        expect(request.url.queryParameters['year'], '2026');
        expect(request.url.queryParameters['scope'], '2');
        return http.Response(
          jsonEncode({
            'year': 2026,
            'total_count': 2,
            'recommendations': [
              {
                'recommendation_id': 1,
                'scope': 2,
                'priority': 'high',
                'title': 'PLTS Atap',
                'description': 'Pasang PLTS di atap pabrik.',
              },
              {
                'recommendation_id': 2,
                'scope': 2,
                'priority': 'medium',
                'status': 'evaluating',
                'title': 'Audit LED',
                'description': 'Ganti lampu ke LED.',
                'potential_reduction_ton': 42,
              },
            ],
          }),
          200,
        );
      });

      final repo = RemoteDashboardRepository(apiClient: client);
      final res = await repo.getRecommendations(year: 2026, scope: '2');
      expect(res.isSuccess, isTrue);
      expect(res.data!.recommendations, hasLength(2));

      final first = res.data!.recommendations[0];
      expect(first.status, 'recommended');
      expect(first.potentialReductionTon, isNull);

      final second = res.data!.recommendations[1];
      expect(second.status, 'evaluating');
      expect(second.potentialReductionTon, 42.0);
      assertStandardHeaders(
        requests[0],
        expectsAuth: true,
        expectsJsonBody: false,
      );
    });
  });
}
