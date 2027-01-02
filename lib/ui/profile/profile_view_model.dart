import 'package:c_metric/app/app.dart';
import 'package:c_metric/domain/models/company_profile.dart';
import 'package:c_metric/domain/results/action_result.dart';
import 'package:c_metric/domain/rules/emission_rules.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/domain/usecases/auth/logout_usecase.dart';
import 'package:c_metric/domain/usecases/profile/get_profile_usecase.dart';
import 'package:c_metric/domain/usecases/profile/save_profile_usecase.dart';
import 'package:flutter/foundation.dart';

class ProfileViewModel extends ChangeNotifier {
  final GetProfileUseCase getProfileUseCase;
  final SaveProfileUseCase saveProfileUseCase;
  final LogoutUseCase logoutUseCase;
  final SessionController sessionController;

  CompanyProfile? _profile;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isLoggingOut = false;
  String? _errorMessage;
  bool _isDisposed = false;

  ProfileViewModel({
    required this.getProfileUseCase,
    required this.saveProfileUseCase,
    required this.logoutUseCase,
    required this.sessionController,
  });

  CompanyProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isLoggingOut => _isLoggingOut;
  String? get errorMessage => _errorMessage;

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

  void seedProfile(CompanyProfile profile) {
    _profile = profile;
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      _safeNotify();
    }
  }

  String? validateCompanyName(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'Masukkan nama perusahaan dulu ya.';
    }
    return null;
  }

  String? validateIndustrySector(String? value) {
    if ((value ?? '').trim().isEmpty) {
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

  String? validateEnvironmentalDoc(String? value) {
    final trimmed = (value ?? '').trim();
    if (!AppMessages.environmentalDocs.contains(trimmed)) {
      return 'Pilih dokumen lingkungan AMDAL atau UKL-UPL.';
    }
    return null;
  }

  String? validateProvince(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'Pilih provinsi lokasi perusahaan dulu ya.';
    }
    return null;
  }

  String? validateIndustrialArea(String? value) {
    return null;
  }

  Future<ActionResult<CompanyProfile>> loadProfile() async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotify();

    final result = await getProfileUseCase();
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

    _profile = result.data;
    _safeNotify();
    return result;
  }

  Future<ActionResult<String>> saveProfile({
    required String companyName,
    required String industrySector,
    required String nib,
    required String companyAddress,
    required String postalCode,
    required String environmentalDoc,
    required String province,
    required String industrialArea,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    _safeNotify();

    final current = _profile;
    final updated = CompanyProfile(
      companyName: companyName.trim(),
      industrySector: industrySector.trim(),
      nib: nib.trim(),
      companyAddress: companyAddress.trim(),
      postalCode: postalCode.trim(),
      email: current?.email ?? '',
      environmentalDoc: environmentalDoc.trim(),
      province: province.trim(),
      industrialArea: industrialArea.trim(),
      activeFacilities: current?.activeFacilities,
      annualCapacityTon: current?.annualCapacityTon,
      employeeCount: current?.employeeCount,
    );

    final result = await saveProfileUseCase(updated);
    if (_isDisposed) {
      return result;
    }
    _isSaving = false;

    if (result.isFailure) {
      _errorMessage = result.message;
      _safeNotify();
      if (result.isUnauthorized) {
        await sessionController.handleUnauthorized();
      }
      return result;
    }

    _profile = updated;
    sessionController.onProfileCompleted(companyName: updated.companyName);
    _safeNotify();
    return result;
  }

  Future<void> logout() async {
    _isLoggingOut = true;
    _safeNotify();
    await logoutUseCase();
    sessionController.onLoggedOut();
    _isLoggingOut = false;
    _safeNotify();
  }
}
