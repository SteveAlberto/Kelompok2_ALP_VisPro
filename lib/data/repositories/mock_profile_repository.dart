import 'package:c_metric/data/repositories/mock_data_store.dart';
import 'package:c_metric/data/repositories/profile_repository.dart';
import 'package:c_metric/domain/models/company_profile.dart';
import 'package:c_metric/domain/results/action_result.dart';
import 'package:c_metric/domain/rules/messages.dart';

class MockProfileRepository implements ProfileRepository {
  final MockDataStore store;

  MockProfileRepository({required this.store});

  @override
  Future<ActionResult<CompanyProfile>> getProfile() async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    final account = await store.resolveActiveAccount();
    if (account == null) {
      return ActionResult.failure(
        AppMessages.sessionExpired,
        isUnauthorized: true,
      );
    }
    return ActionResult.success(account.profile);
  }

  @override
  Future<ActionResult<String>> saveProfile(CompanyProfile profile) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    final account = await store.resolveActiveAccount();
    if (account == null) {
      return ActionResult.failure(
        AppMessages.sessionExpired,
        isUnauthorized: true,
      );
    }

    final cleanCompany = profile.companyName.trim();
    if (cleanCompany.isEmpty) {
      return ActionResult.failure('Masukkan nama perusahaan dulu ya.');
    }

    final cleanSector = profile.industrySector.trim();
    if (cleanSector.isEmpty) {
      return ActionResult.failure('Lengkapi semua kolom wajib dulu ya.');
    }

    final nib = profile.nib.trim();
    if (nib.length != 13 || !RegExp(r'^\d{13}$').hasMatch(nib)) {
      return ActionResult.failure(
        'Nomor NIB harus terdiri dari tepat 13 angka.',
      );
    }

    final address = profile.companyAddress.trim();
    if (address.isEmpty) {
      return ActionResult.failure('Lengkapi semua kolom wajib dulu ya.');
    }

    final postalCode = profile.postalCode.trim();
    if (postalCode.length != 5 || !RegExp(r'^\d{5}$').hasMatch(postalCode)) {
      return ActionResult.failure(
        'Kode pos harus terdiri dari tepat 5 angka.',
      );
    }

    final doc = (profile.environmentalDoc ?? '').trim();
    if (!AppMessages.environmentalDocs.contains(doc)) {
      return ActionResult.failure(
        'Pilih dokumen lingkungan AMDAL atau UKL-UPL.',
      );
    }

    final province = (profile.province ?? '').trim();
    if (province.isEmpty) {
      return ActionResult.failure('Lengkapi semua kolom wajib dulu ya.');
    }

    if ((profile.activeFacilities != null && profile.activeFacilities! < 0) ||
        (profile.annualCapacityTon != null && profile.annualCapacityTon! < 0) ||
        (profile.employeeCount != null && profile.employeeCount! < 0)) {
      return ActionResult.failure(
        'Nilai fasilitas, kapasitas, dan karyawan tidak boleh negatif.',
      );
    }

    final rawIndustrialArea = (profile.industrialArea ?? '').trim();
    final industrialArea = rawIndustrialArea.isEmpty ? null : rawIndustrialArea;

    account.profile = account.profile.copyWith(
      companyName: cleanCompany,
      industrySector: cleanSector,
      nib: nib,
      companyAddress: address,
      postalCode: postalCode,
      environmentalDoc: doc,
      province: province,
      industrialArea: industrialArea,
      activeFacilities: profile.activeFacilities,
      annualCapacityTon: profile.annualCapacityTon,
      employeeCount: profile.employeeCount,
    );
    account.profileCompleted = true;

    await store.storageService.updateProfileCompleted(
      true,
      companyName: cleanCompany,
    );

    return ActionResult.success(
      'Profil perusahaan berhasil disimpan.',
      message: 'Profil perusahaan berhasil disimpan.',
    );
  }
}
