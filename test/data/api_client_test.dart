import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:c_metric/data/services/api_client.dart';
import 'package:c_metric/data/services/storage_service.dart';
import 'package:c_metric/domain/models/auth_session.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late StorageService storageService;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    storageService = StorageService();
  });

  group('StorageService', () {
    test('saves, loads, updates, and clears session without expiry', () async {
      const session = AuthSession(
        authKey: 'tok_123',
        companyName: 'PT Nusantara Kimia Industri',
        profileCompleted: false,
      );

      await storageService.saveSession(session);

      final loaded = await storageService.loadSession();
      expect(loaded, isNotNull);
      expect(loaded!.authKey, 'tok_123');
      expect(loaded.companyName, 'PT Nusantara Kimia Industri');
      expect(loaded.profileCompleted, isFalse);
      expect(await storageService.loadAuthKey(), 'tok_123');
      expect(
        await storageService.loadCompanyName(),
        'PT Nusantara Kimia Industri',
      );
      expect(await storageService.isProfileCompleted(), isFalse);

      await storageService.updateProfileCompleted(
        true,
        companyName: 'PT Nusantara Baru',
      );
      expect(await storageService.isProfileCompleted(), isTrue);
      expect(await storageService.loadCompanyName(), 'PT Nusantara Baru');

      await storageService.clearSession();
      expect(await storageService.loadSession(), isNull);
      expect(await storageService.loadAuthKey(), isNull);
      expect(await storageService.loadCompanyName(), isNull);
      expect(await storageService.isProfileCompleted(), isFalse);
    });

    test('saves and loads categories cache from list or object payload', () async {
      await storageService.saveCategoriesList([
        {
          'category_id': 1,
          'scope': 1,
          'code': 'kendaraan_operasional',
          'name': 'Kendaraan Operasional',
          'supports_estimate': true,
        },
      ]);

      final fromList = await storageService.loadCategoriesCache();
      expect(fromList, hasLength(1));
      expect(fromList!.first['category_id'], 1);

      await storageService.saveCategoriesCache(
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
      );

      final fromMap = await storageService.loadCategoriesCache();
      expect(fromMap, hasLength(1));
      expect(fromMap!.first['category_id'], 6);

      await storageService.clearCategoriesCache();
      expect(await storageService.loadCategoriesCache(), isNull);
    });
  });

  group('ApiClient headers and trailing slash', () {
    test('normalizes trailing slash and sends required headers', () async {
      final capturedRequests = <http.Request>[];
      await storageService.saveSession(
        const AuthSession(
          authKey: 'auth_abc',
          companyName: 'PT Test',
          profileCompleted: true,
        ),
      );

      final mockHttp = MockClient((request) async {
        capturedRequests.add(request);
        return http.Response(jsonEncode({'ok': true}), 200);
      });

      final client = ApiClient(
        baseUrl: 'http://10.0.2.2:8000',
        apiKey: 'secret_api_key',
        storageService: storageService,
        httpClient: mockHttp,
      );

      await client.post(
        '/api/login',
        body: {'email': 'a@b.com', 'password': 'Password1'},
        requiresAuth: false,
      );
      await client.get(
        'api/items',
        queryParameters: {'year': '2026', 'category_id': '1'},
      );
      await client.patch(
        '///api/categories/1/status///',
        body: {'year': 2026, 'status': 'recorded'},
      );
      await client.post('api/logout');
      await client.delete('api/items/10');

      expect(capturedRequests, hasLength(5));

      final loginReq = capturedRequests[0];
      expect(loginReq.url.toString(), 'http://10.0.2.2:8000/api/login/');
      expect(loginReq.headers['api_key'], 'secret_api_key');
      expect(loginReq.headers.containsKey('auth_key'), isFalse);
      expect(loginReq.headers['Content-Type'], 'application/json');

      final getReq = capturedRequests[1];
      expect(
        getReq.url.toString(),
        'http://10.0.2.2:8000/api/items/?year=2026&category_id=1',
      );
      expect(getReq.headers['api_key'], 'secret_api_key');
      expect(getReq.headers['auth_key'], 'auth_abc');
      expect(getReq.headers.containsKey('Content-Type'), isFalse);

      final patchReq = capturedRequests[2];
      expect(
        patchReq.url.toString(),
        'http://10.0.2.2:8000/api/categories/1/status/',
      );
      expect(patchReq.headers['api_key'], 'secret_api_key');
      expect(patchReq.headers['auth_key'], 'auth_abc');
      expect(patchReq.headers['Content-Type'], 'application/json');

      final logoutReq = capturedRequests[3];
      expect(logoutReq.url.toString(), 'http://10.0.2.2:8000/api/logout/');
      expect(logoutReq.headers['api_key'], 'secret_api_key');
      expect(logoutReq.headers['auth_key'], 'auth_abc');
      expect(logoutReq.headers['Content-Type'], 'application/json');

      final deleteReq = capturedRequests[4];
      expect(deleteReq.url.toString(), 'http://10.0.2.2:8000/api/items/10/');
      expect(deleteReq.headers['api_key'], 'secret_api_key');
      expect(deleteReq.headers['auth_key'], 'auth_abc');
      expect(deleteReq.headers.containsKey('Content-Type'), isFalse);
    });
  });

  group('ApiClient error mapping and 401 auto-logout', () {
    test('maps 400, 403, 404, 409, 429, and 500 to friendly messages', () async {
      final scenarios = <Map<String, Object>>[
        {
          'status': 400,
          'error': 'NIB must be 13 digits.',
          'expected': 'Nomor NIB harus terdiri dari tepat 13 angka.',
        },
        {
          'status': 400,
          'error': 'Postal code must be 5 digits.',
          'expected': 'Kode pos harus terdiri dari tepat 5 angka.',
        },
        {
          'status': 403,
          'error': 'API key is missing.',
          'expected': AppMessages.connectionConfigError,
        },
        {
          'status': 404,
          'error': 'Item not found.',
          'expected': 'Data tidak ditemukan atau sudah dihapus.',
        },
        {
          'status': 409,
          'error': 'Email is already registered.',
          'expected': 'Email ini sudah terdaftar. Silakan masuk.',
        },
        {
          'status': 429,
          'error': 'Too many attempts. Please try again later.',
          'expected': AppMessages.tooManyAttempts,
        },
        {
          'status': 500,
          'error': 'Something went wrong. Please try again later.',
          'expected': AppMessages.serverBusy,
        },
      ];

      var index = 0;
      final mockHttp = MockClient((request) async {
        final current = scenarios[index];
        index += 1;
        return http.Response(
          jsonEncode({'error': current['error']}),
          current['status'] as int,
        );
      });

      final client = ApiClient(
        baseUrl: 'http://10.0.2.2:8000/',
        apiKey: 'key',
        storageService: storageService,
        httpClient: mockHttp,
      );

      for (final scenario in scenarios) {
        final result = await client.get('api/profile/', requiresAuth: false);
        expect(result.isSuccess, isFalse);
        expect(result.statusCode, scenario['status']);
        expect(result.errorMessage, scenario['expected']);
      }
    });

    test('triggers onSessionExpired once per expired token and never on login/logout', () async {
      var expiredCallbacks = 0;

      final mockHttp = MockClient((request) async {
        if (request.url.path.endsWith('/api/login/')) {
          return http.Response(
            jsonEncode({'error': 'Incorrect email or password.'}),
            401,
          );
        }
        return http.Response(
          jsonEncode({'error': 'Invalid Auth key.'}),
          401,
        );
      });

      final client = ApiClient(
        baseUrl: 'http://10.0.2.2:8000/',
        apiKey: 'key',
        storageService: storageService,
        httpClient: mockHttp,
        onSessionExpired: () {
          expiredCallbacks += 1;
        },
      );

      final loginFailure = await client.post(
        'api/login/',
        body: {'email': 'a@b.com', 'password': 'wrong'},
        requiresAuth: false,
      );
      expect(loginFailure.isUnauthorized, isFalse);
      expect(loginFailure.errorMessage, 'Email atau kata sandi belum cocok.');
      expect(expiredCallbacks, 0);

      await storageService.saveSession(
        const AuthSession(
          authKey: 'token_1',
          companyName: 'PT A',
          profileCompleted: true,
        ),
      );

      final parallelResults = await Future.wait([
        client.get('api/dashboard/'),
        client.get('api/categories/summary/'),
      ]);
      expect(parallelResults[0].isUnauthorized, isTrue);
      expect(parallelResults[1].isUnauthorized, isTrue);
      expect(expiredCallbacks, 1);
      expect(await storageService.loadSession(), isNull);

      await storageService.saveSession(
        const AuthSession(
          authKey: 'token_2',
          companyName: 'PT A',
          profileCompleted: true,
        ),
      );

      final logoutResult = await client.post('api/logout/');
      expect(logoutResult.isUnauthorized, isTrue);
      expect(expiredCallbacks, 1);
      expect(await storageService.loadSession(), isNull);

      await storageService.saveSession(
        const AuthSession(
          authKey: 'token_3',
          companyName: 'PT A',
          profileCompleted: true,
        ),
      );

      final nextExpired = await client.get('api/profile/');
      expect(nextExpired.isUnauthorized, isTrue);
      expect(expiredCallbacks, 2);
    });

    test('does not trigger onSessionExpired on 401 Invalid API key', () async {
      var expiredCallbacks = 0;
      await storageService.saveSession(
        const AuthSession(
          authKey: 'token_valid',
          companyName: 'PT A',
          profileCompleted: true,
        ),
      );

      final mockHttp = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Invalid API key.'}),
          401,
        );
      });

      final client = ApiClient(
        baseUrl: 'http://10.0.2.2:8000/',
        apiKey: 'bad_key',
        storageService: storageService,
        httpClient: mockHttp,
        onSessionExpired: () {
          expiredCallbacks += 1;
        },
      );

      final res = await client.get('api/profile/');
      expect(res.isUnauthorized, isFalse);
      expect(res.errorMessage, AppMessages.connectionConfigError);
      expect(expiredCallbacks, 0);
      expect(await storageService.loadAuthKey(), 'token_valid');
    });

    test('handles timeout, socket, client, and invalid JSON errors safely', () async {
      final exceptions = <Object>[
        TimeoutException('timeout'),
        const SocketException('no network'),
        http.ClientException('connection closed'),
      ];

      for (final exception in exceptions) {
        final mockHttp = MockClient((request) async => throw exception);
        final client = ApiClient(
          baseUrl: 'http://10.0.2.2:8000/',
          apiKey: 'key',
          storageService: storageService,
          httpClient: mockHttp,
        );

        final res = await client.get('api/profile/', requiresAuth: false);
        expect(res.isSuccess, isFalse);
        expect(res.statusCode, 0);
        expect(res.errorMessage, AppMessages.networkError);
      }

      final badJsonClient = ApiClient(
        baseUrl: 'http://10.0.2.2:8000/',
        apiKey: 'key',
        storageService: storageService,
        httpClient: MockClient(
          (request) async => http.Response('<html>502 Bad Gateway</html>', 502),
        ),
      );

      final badJsonRes = await badJsonClient.get(
        'api/profile/',
        requiresAuth: false,
      );
      expect(badJsonRes.isSuccess, isFalse);
      expect(badJsonRes.errorMessage, AppMessages.serverBusy);
    });
  });
}
