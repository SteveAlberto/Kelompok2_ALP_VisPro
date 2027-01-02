import 'package:c_metric/data/repositories/auth_repository.dart';
import 'package:c_metric/domain/results/action_result.dart';
import 'package:c_metric/domain/rules/emission_rules.dart';

class RegisterUseCase {
  final AuthRepository authRepository;

  const RegisterUseCase({required this.authRepository});

  Future<ActionResult<String>> call({
    required String companyName,
    required String industrySector,
    required String nib,
    required String companyAddress,
    required String postalCode,
    required String email,
    required String password,
    required String passwordConfirm,
  }) async {
    final error = EmissionRules.validateRegister(
      companyName: companyName,
      industrySector: industrySector,
      nib: nib,
      companyAddress: companyAddress,
      postalCode: postalCode,
      email: email,
      password: password,
      passwordConfirm: passwordConfirm,
    );
    if (error != null) {
      return ActionResult.failure(error);
    }

    return authRepository.register(
      companyName: companyName.trim(),
      industrySector: industrySector.trim(),
      nib: nib.trim(),
      companyAddress: companyAddress.trim(),
      postalCode: postalCode.trim(),
      email: email.trim().toLowerCase(),
      password: password,
      passwordConfirm: passwordConfirm,
    );
  }
}
