import 'package:c_metric/app/app.dart';
import 'package:c_metric/data/repositories/auth_repository.dart';
import 'package:c_metric/data/repositories/profile_repository.dart';
import 'package:c_metric/domain/models/company_profile.dart';
import 'package:c_metric/domain/results/action_result.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:flutter/foundation.dart';

class ProfileViewModel extends ChangeNotifier {
  final ProfileRepository profileRepository;
  final AuthRepository authRepository;
  final SessionController sessionController;

  CompanyProfile? _profile;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isLoggingOut = false;
  String? _errorMessage;

  ProfileViewModel({
    required this.profileRepository,
    required this.authRepository,
    required this.sessionController,
  });

  CompanyProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isLoggingOut => _isLoggingOut;
  String? get errorMessage => _errorMessage;

  void seedProfile(CompanyProfile profile) {
    _profile = profile;
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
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
    if (!RegExp(r'^\d{13}$').hasMatch(trimmed)) {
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
    if (!RegExp(r'^\d{5}$').hasMatch(trimmed)) {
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
    if ((value ?? '').trim().isEmpty) {
      return 'Masukkan nama kawasan industri atau lokasi pabrik dulu ya.';
    }
    return null;
  }

  Future<ActionResult<CompanyProfile>> loadProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await profileRepository.getProfile();
    _isLoading = false;

    if (result.isFailure || result.data == null) {
      _errorMessage = result.message;
      notifyListeners();
      if (result.isUnauthorized) {
        await sessionController.handleUnauthorized();
      }
      return result;
    }

    _profile = result.data;
    notifyListeners();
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
    notifyListeners();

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

    final result = await profileRepository.saveProfile(updated);
    _isSaving = false;

    if (result.isFailure) {
      _errorMessage = result.message;
      notifyListeners();
      if (result.isUnauthorized) {
        await sessionController.handleUnauthorized();
      }
      return result;
    }

    _profile = updated;
    await authRepository.markProfileCompleted(companyName: updated.companyName);
    sessionController.onProfileCompleted(companyName: updated.companyName);
    notifyListeners();
    return result;
  }

  Future<void> logout() async {
    _isLoggingOut = true;
    notifyListeners();
    await sessionController.logout();
    _isLoggingOut = false;
    notifyListeners();
  }
}
