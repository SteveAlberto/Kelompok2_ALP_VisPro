import 'package:c_metric/app/app.dart';
import 'package:c_metric/domain/models/auth_session.dart';
import 'package:c_metric/domain/results/action_result.dart';
import 'package:c_metric/domain/rules/emission_rules.dart';
import 'package:c_metric/domain/usecases/auth/login_usecase.dart';
import 'package:c_metric/domain/usecases/auth/register_usecase.dart';
import 'package:flutter/foundation.dart';

class AuthViewModel extends ChangeNotifier {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final SessionController sessionController;

  bool _isLoading = false;
  String? _errorMessage;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isDisposed = false;

  AuthViewModel({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.sessionController,
  });

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get obscurePassword => _obscurePassword;
  bool get obscureConfirmPassword => _obscureConfirmPassword;

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    _safeNotify();
  }

  void toggleConfirmPasswordVisibility() {
    _obscureConfirmPassword = !_obscureConfirmPassword;
    _safeNotify();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      _safeNotify();
    }
  }

  bool hasMinLength(String password) => password.length >= 8;

  bool hasUppercase(String password) => RegExp(r'[A-Z]').hasMatch(password);

  bool hasNumber(String password) => RegExp(r'[0-9]').hasMatch(password);

  String? validateEmail(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Masukkan email resmi perusahaan dulu ya.';
    }
    if (!EmissionRules.isValidEmail(trimmed)) {
      return 'Format email belum sesuai.';
    }
    return null;
  }

  String? validateLoginPassword(String? value) {
    if ((value ?? '').isEmpty) {
      return 'Masukkan kata sandi dulu ya.';
    }
    return null;
  }

  String? validateCompanyName(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Masukkan nama perusahaan dulu ya.';
    }
    return null;
  }

  String? validateIndustrySector(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Pilih sektor industri perusahaan dulu ya.';
    }
    return null;
  }

  String? validateNib(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Masukkan Nomor Induk Berusaha dulu ya.';
    }
    if (!EmissionRules.isValidNib(trimmed)) {
      return 'Nomor NIB harus terdiri dari tepat 13 angka.';
    }
    return null;
  }

  String? validateCompanyAddress(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Masukkan alamat lengkap perusahaan dulu ya.';
    }
    if (trimmed.length < 8) {
      return 'Tulis alamat lebih lengkap (jalan, kecamatan, kota).';
    }
    return null;
  }

  String? validatePostalCode(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Masukkan kode pos perusahaan dulu ya.';
    }
    if (!EmissionRules.isValidPostalCode(trimmed)) {
      return 'Kode pos harus terdiri dari tepat 5 angka.';
    }
    return null;
  }

  String? validateRegisterPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Buat kata sandi akun dulu ya.';
    }
    if (!EmissionRules.isValidPassword(password)) {
      return 'Kata sandi minimal 8 karakter dan wajib ada huruf besar serta angka.';
    }
    return null;
  }

  String? validatePasswordConfirm(String? value, String password) {
    final confirm = value ?? '';
    if (confirm.isEmpty) {
      return 'Ulangi kata sandi untuk konfirmasi.';
    }
    if (confirm != password) {
      return 'Konfirmasi kata sandi belum sama.';
    }
    return null;
  }

  Future<ActionResult<AuthSession>> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotify();

    final result = await loginUseCase(
      email: email.trim(),
      password: password,
    );
    if (_isDisposed) {
      return result;
    }

    _isLoading = false;

    if (result.isFailure || result.data == null) {
      _errorMessage = result.message;
      _safeNotify();
      if (result.isUnauthorized) {
        await sessionController.handleUnauthorized();
      }
      return result;
    }

    _safeNotify();
    sessionController.onLoggedIn(result.data!);
    return result;
  }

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
    _isLoading = true;
    _errorMessage = null;
    _safeNotify();

    final result = await registerUseCase(
      companyName: companyName.trim(),
      industrySector: industrySector.trim(),
      nib: nib.trim(),
      companyAddress: companyAddress.trim(),
      postalCode: postalCode.trim(),
      email: email.trim().toLowerCase(),
      password: password,
      passwordConfirm: passwordConfirm,
    );
    if (_isDisposed) {
      return result;
    }

    _isLoading = false;

    if (result.isFailure) {
      _errorMessage = result.message;
    }
    _safeNotify();
    return result;
  }
}
