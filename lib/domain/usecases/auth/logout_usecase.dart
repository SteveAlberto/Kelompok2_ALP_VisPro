import 'package:c_metric/data/repositories/auth_repository.dart';
import 'package:c_metric/domain/results/action_result.dart';

class LogoutUseCase {
  final AuthRepository authRepository;

  const LogoutUseCase({required this.authRepository});

  Future<ActionResult<void>> call() {
    return authRepository.logout();
  }
}
