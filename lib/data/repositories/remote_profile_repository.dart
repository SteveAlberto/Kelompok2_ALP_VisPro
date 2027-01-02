import 'package:c_metric/data/repositories/profile_repository.dart';
import 'package:c_metric/data/services/api_client.dart';
import 'package:c_metric/data/services/storage_service.dart';
import 'package:c_metric/domain/models/company_profile.dart';
import 'package:c_metric/domain/results/action_result.dart';

class RemoteProfileRepository implements ProfileRepository {
  final ApiClient apiClient;
  final StorageService storageService;

  RemoteProfileRepository({
    required this.apiClient,
    required this.storageService,
  });

  @override
  Future<ActionResult<CompanyProfile>> getProfile() async {
    final response = await apiClient.get(
      'api/profile/',
      requiresAuth: true,
    );

    if (!response.isSuccess) {
      return ActionResult.failure(
        response.errorMessage,
        isUnauthorized: response.isUnauthorized,
      );
    }

    final profile = CompanyProfile.fromJson(response.body);
    return ActionResult.success(profile);
  }

  @override
  Future<ActionResult<String>> saveProfile(CompanyProfile profile) async {
    final response = await apiClient.post(
      'api/profile/',
      requiresAuth: true,
      body: profile.toSavePayload(),
    );

    if (!response.isSuccess) {
      return ActionResult.failure(
        response.errorMessage,
        isUnauthorized: response.isUnauthorized,
      );
    }

    await storageService.updateProfileCompleted(
      true,
      companyName: profile.companyName.trim(),
    );

    const successMessage = 'Profil perusahaan berhasil disimpan.';
    return ActionResult.success(
      successMessage,
      message: successMessage,
    );
  }
}
