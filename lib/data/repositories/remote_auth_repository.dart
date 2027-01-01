import 'package:c_metric/data/repositories/auth_repository.dart';
import 'package:c_metric/data/services/api_client.dart';
import 'package:c_metric/data/services/storage_service.dart';
import 'package:c_metric/domain/models/auth_session.dart';
import 'package:c_metric/domain/results/action_result.dart';
import 'package:c_metric/domain/rules/messages.dart';

class RemoteAuthRepository implements AuthRepository {
  final ApiClient apiClient;
  final StorageService storageService;

  RemoteAuthRepository({
    required this.apiClient,
    required this.storageService,
  });

  @override
  Future<ActionResult<String>> register({
    required String companyName,
    required String industrySector,
    required String nib,
    required String companyAddress,
    required String postalCode,
    required String email,
    required String password,
    required String passwordConfirm,
  }) async {
    final response = await apiClient.post(
      'api/register/',
      requiresAuth: false,
      body: {
        'company_name': companyName.trim(),
        'industry_sector': industrySector.trim(),
        'nib': nib.trim(),
        'company_address': companyAddress.trim(),
        'postal_code': postalCode.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
        'password_confirm': passwordConfirm,
      },
    );

    if (!response.isSuccess) {
      return ActionResult.failure(
        response.errorMessage,
        isUnauthorized: response.isUnauthorized,
      );
    }

    const successMessage =
        'Pendaftaran berhasil. Silakan masuk dengan akun barumu.';
    return ActionResult.success(
      successMessage,
      message: successMessage,
    );
  }

  @override
  Future<ActionResult<AuthSession>> login({
    required String email,
    required String password,
  }) async {
    final response = await apiClient.post(
      'api/login/',
      requiresAuth: false,
      body: {
        'email': email.trim().toLowerCase(),
        'password': password,
      },
    );

    if (!response.isSuccess) {
      return ActionResult.failure(
        response.errorMessage,
        isUnauthorized: response.isUnauthorized,
      );
    }

    final session = AuthSession.fromJson(response.body);
    if (session.authKey.isEmpty) {
      return ActionResult.failure(AppMessages.serverBusy);
    }

    await storageService.saveSession(session);
    return ActionResult.success(session);
  }

  @override
  Future<ActionResult<void>> logout() async {
    final authKey = await storageService.loadAuthKey();
    if (authKey != null && authKey.isNotEmpty) {
      await apiClient.post('api/logout/', requiresAuth: true);
    }
    await storageService.clearSession();
    return ActionResult.success(
      null,
      message: 'Berhasil keluar dari akun.',
    );
  }

  @override
  Future<AuthSession?> getSavedSession() {
    return storageService.loadSession();
  }

  @override
  Future<void> markProfileCompleted({String? companyName}) {
    return storageService.updateProfileCompleted(
      true,
      companyName: companyName?.trim(),
    );
  }
}
