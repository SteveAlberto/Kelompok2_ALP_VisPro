import 'package:c_metric/data/repositories/auth_repository.dart';
import 'package:c_metric/data/repositories/profile_repository.dart';
import 'package:c_metric/domain/models/company_profile.dart';
import 'package:c_metric/domain/results/action_result.dart';
import 'package:c_metric/domain/rules/emission_rules.dart';

class SaveProfileUseCase {
  final ProfileRepository profileRepository;
  final AuthRepository authRepository;

  const SaveProfileUseCase({
    required this.profileRepository,
    required this.authRepository,
  });

  Future<ActionResult<String>> call(CompanyProfile profile) async {
    final error = EmissionRules.validateProfile(profile);
    if (error != null) {
      return ActionResult.failure(error);
    }

    final result = await profileRepository.saveProfile(profile);
    if (result.isSuccess) {
      await authRepository.markProfileCompleted(
        companyName: profile.companyName.trim(),
      );
    }
    return result;
  }
}
