import 'package:c_metric/data/repositories/auth_repository.dart';
import 'package:c_metric/domain/models/auth_session.dart';
import 'package:c_metric/domain/results/action_result.dart';
import 'package:c_metric/domain/rules/emission_rules.dart';

class LoginUseCase {
  final AuthRepository authRepository;

  const LoginUseCase({required this.authRepository});

  Future<ActionResult<AuthSession>> call({
    required String email,
    required String password,
  }) async {
    final error = EmissionRules.validateLogin(
      email: email,
      password: password,
    );
    if (error != null) {
      return ActionResult.failure(error);
    }

    return authRepository.login(
      email: email.trim().toLowerCase(),
      password: password,
    );
  }
}
