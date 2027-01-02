import 'package:c_metric/domain/models/company_profile.dart';
import 'package:c_metric/domain/models/emission_category.dart';
import 'package:c_metric/domain/rules/messages.dart';

class EmissionRules {
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _nibRegex = RegExp(r'^\d{13}$');
  static final RegExp _postalCodeRegex = RegExp(r'^\d{5}$');
  static final RegExp _periodRegex = RegExp(r'^(\d{4})-(0[1-9]|1[0-2])$');

  static bool isValidEmail(String email) {
    return _emailRegex.hasMatch(email.trim());
  }

  static bool isValidNib(String nib) {
    return _nibRegex.hasMatch(nib.trim());
  }

  static bool isValidPostalCode(String postalCode) {
    return _postalCodeRegex.hasMatch(postalCode.trim());
  }

  static bool isValidPassword(String password) {
    final hasUpper = RegExp(r'[A-Z]').hasMatch(password);
    final hasDigit = RegExp(r'[0-9]').hasMatch(password);
    return password.length >= 8 && hasUpper && hasDigit;
  }

  static bool isValidYear(int year) {
    return year >= 2000 && year <= 2100;
  }

  static bool isValidScopeFilter(String scope) {
    return scope == 'all' || scope == '1' || scope == '2' || scope == '3';
  }

  static String? validateLogin({
    required String email,
    required String password,
  }) {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty) {
      return 'Masukkan email resmi perusahaan dulu ya.';
    }
    if (!isValidEmail(cleanEmail)) {
      return 'Format email perusahaan belum valid.';
    }
    if (password.isEmpty) {
      return 'Masukkan kata sandi dulu ya.';
    }
    return null;
  }

  static String? validateRegister({
    required String companyName,
    required String industrySector,
    required String nib,
    required String companyAddress,
    required String postalCode,
    required String email,
    required String password,
    required String passwordConfirm,
  }) {
    if (companyName.trim().isEmpty ||
        industrySector.trim().isEmpty ||
        nib.trim().isEmpty ||
        companyAddress.trim().isEmpty ||
        postalCode.trim().isEmpty ||
        email.trim().isEmpty ||
        password.isEmpty ||
        passwordConfirm.isEmpty) {
      return 'Lengkapi semua kolom wajib dulu ya.';
    }
    if (!isValidEmail(email)) {
      return 'Format email perusahaan belum valid.';
    }
    if (!isValidNib(nib)) {
      return 'Nomor NIB harus terdiri dari tepat 13 angka.';
    }
    if (!isValidPostalCode(postalCode)) {
      return 'Kode pos harus terdiri dari tepat 5 angka.';
    }
    if (!isValidPassword(password)) {
      return 'Kata sandi minimal 8 karakter dan wajib ada huruf besar serta angka.';
    }
    if (password != passwordConfirm) {
      return 'Konfirmasi kata sandi belum sama.';
    }
    return null;
  }

  static String? validateProfile(CompanyProfile profile) {
    if (profile.companyName.trim().isEmpty) {
      return 'Masukkan nama perusahaan dulu ya.';
    }
    if (profile.industrySector.trim().isEmpty ||
        profile.companyAddress.trim().isEmpty ||
        (profile.province ?? '').trim().isEmpty) {
      return 'Lengkapi semua kolom wajib dulu ya.';
    }
    if (!isValidNib(profile.nib)) {
      return 'Nomor NIB harus terdiri dari tepat 13 angka.';
    }
    if (!isValidPostalCode(profile.postalCode)) {
      return 'Kode pos harus terdiri dari tepat 5 angka.';
    }
    final doc = (profile.environmentalDoc ?? '').trim();
    if (!AppMessages.environmentalDocs.contains(doc)) {
      return 'Pilih dokumen lingkungan AMDAL atau UKL-UPL.';
    }
    if ((profile.activeFacilities != null && profile.activeFacilities! < 0) ||
        (profile.annualCapacityTon != null && profile.annualCapacityTon! < 0) ||
        (profile.employeeCount != null && profile.employeeCount! < 0)) {
      return 'Nilai fasilitas, kapasitas, dan karyawan tidak boleh negatif.';
    }
    return null;
  }

  static String? validatePeriodRange(String periodStart, String periodEnd) {
    final startMatch = _periodRegex.firstMatch(periodStart.trim());
    final endMatch = _periodRegex.firstMatch(periodEnd.trim());
    if (startMatch == null || endMatch == null) {
      return 'Bulan selesai tidak boleh lebih awal dari bulan mulai dan harus di tahun yang sama.';
    }
    final startYear = int.parse(startMatch.group(1)!);
    final startMonth = int.parse(startMatch.group(2)!);
    final endYear = int.parse(endMatch.group(1)!);
    final endMonth = int.parse(endMatch.group(2)!);
    if (startYear != endYear || endMonth < startMonth) {
      return 'Bulan selesai tidak boleh lebih awal dari bulan mulai dan harus di tahun yang sama.';
    }
    return null;
  }

  static bool hasCompleteEstimateDetails(
    int categoryId,
    Map<String, dynamic> details,
  ) {
    if (categoryId == 1) {
      final distance = (details['distance_km'] as num?)?.toDouble();
      return distance != null && distance > 0;
    }
    if (categoryId == 11) {
      final spend = (details['spend_idr'] as num?)?.toDouble();
      return spend != null && spend > 0;
    }
    if (categoryId == 12) {
      final loadTon = (details['load_ton'] as num?)?.toDouble();
      final distance = (details['distance_km'] as num?)?.toDouble();
      return loadTon != null &&
          loadTon > 0 &&
          distance != null &&
          distance > 0;
    }
    return false;
  }

  static String? validateEstimateInput({
    required int categoryId,
    required String calculationMethod,
    required int factorId,
    required double quantity,
    required Map<String, dynamic> details,
  }) {
    if (categoryId < 1 || categoryId > 15) {
      return 'Kategori yang dipilih tidak sesuai.';
    }
    if (factorId <= 0) {
      return 'Sumber faktor emisi yang dipilih tidak sesuai.';
    }
    if (calculationMethod != 'actual' && calculationMethod != 'estimate') {
      return 'Pilih metode perhitungan yang tersedia.';
    }
    if (calculationMethod == 'estimate') {
      if (!EmissionCategory.estimateSupportedIds.contains(categoryId)) {
        return 'Kategori ini memakai pengisian jumlah langsung.';
      }
      if (!hasCompleteEstimateDetails(categoryId, details)) {
        return 'Lengkapi rincian perhitungan perkiraan terlebih dulu.';
      }
      return null;
    }
    if (quantity <= 0) {
      return 'Jumlah aktivitas harus berupa angka lebih dari 0.';
    }
    return null;
  }

  static String? validateItemInput({
    required int categoryId,
    required String name,
    required String calculationMethod,
    required int factorId,
    required double quantity,
    required String periodStart,
    required String periodEnd,
    required Map<String, dynamic> details,
  }) {
    if (name.trim().isEmpty) {
      return 'Masukkan nama item dulu ya.';
    }
    final periodError = validatePeriodRange(periodStart, periodEnd);
    if (periodError != null) {
      return periodError;
    }
    return validateEstimateInput(
      categoryId: categoryId,
      calculationMethod: calculationMethod,
      factorId: factorId,
      quantity: quantity,
      details: details,
    );
  }

  static String? validateCategoryStatus({
    required int categoryId,
    required int year,
    required String status,
    int? itemsCount,
  }) {
    if (categoryId < 1 || categoryId > 15) {
      return 'Kategori tidak ditemukan.';
    }
    if (!isValidYear(year)) {
      return 'Tahun laporan yang dipilih tidak valid.';
    }
    if (status != 'recorded' && status != 'not_relevant') {
      return 'Status kategori yang dipilih tidak valid.';
    }
    if (itemsCount != null) {
      if (status == 'recorded' && itemsCount <= 0) {
        return 'Tambahkan minimal 1 data dulu sebelum menyimpan kategori.';
      }
      if (status == 'not_relevant' && itemsCount > 0) {
        return 'Hapus semua data di kategori ini dulu sebelum menandainya tidak dipakai.';
      }
    }
    return null;
  }
}
