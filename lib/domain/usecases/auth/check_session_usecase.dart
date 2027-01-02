import 'package:c_metric/data/repositories/auth_repository.dart';
import 'package:c_metric/domain/models/auth_session.dart';

class CheckSessionUseCase {
  final AuthRepository authRepository;

  const CheckSessionUseCase({required this.authRepository});

  Future<AuthSession?> call() {
    return authRepository.getSavedSession();
  }
}
