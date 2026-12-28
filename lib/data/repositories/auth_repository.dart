import 'package:c_metric/domain/models/auth_session.dart';
import 'package:c_metric/domain/results/action_result.dart';

abstract class AuthRepository {
  Future<ActionResult<String>> register({
    required String companyName,
    required String industrySector,
    required String email,
    required String password,
    required String passwordConfirm,
  });

  Future<ActionResult<AuthSession>> login({
    required String email,
    required String password,
    bool rememberMe = false,
  });

  Future<ActionResult<void>> logout();

  Future<AuthSession?> getSavedSession();

  Future<void> markProfileCompleted({String? companyName});
}
