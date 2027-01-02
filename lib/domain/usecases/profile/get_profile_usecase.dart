import 'package:c_metric/data/repositories/profile_repository.dart';
import 'package:c_metric/domain/models/company_profile.dart';
import 'package:c_metric/domain/results/action_result.dart';

class GetProfileUseCase {
  final ProfileRepository profileRepository;

  const GetProfileUseCase({required this.profileRepository});

  Future<ActionResult<CompanyProfile>> call() {
    return profileRepository.getProfile();
  }
}
