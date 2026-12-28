import 'package:c_metric/domain/models/company_profile.dart';
import 'package:c_metric/domain/results/action_result.dart';

abstract class ProfileRepository {
  Future<ActionResult<CompanyProfile>> getProfile();

  Future<ActionResult<String>> saveProfile(CompanyProfile profile);
}
