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

    if (profile.companyName.trim().isEmpty) {
      return ActionResult.failure('Masukkan nama perusahaan dulu ya.');
    }

    final nib = (profile.nib ?? '').trim();
    if (nib.length != 13 || !RegExp(r'^\d{13}$').hasMatch(nib)) {
      return ActionResult.failure(
        'Nomor NIB harus terdiri dari tepat 13 angka.',
      );
    }

    final doc = (profile.environmentalDoc ?? '').trim();
    if (!AppMessages.environmentalDocs.contains(doc)) {
      return ActionResult.failure(
        'Pilih dokumen lingkungan AMDAL atau UKL-UPL.',
      );
    }

    account.profile = profile.copyWith(
      companyName: profile.companyName.trim(),
      industrySector: profile.industrySector.trim(),
      picName: account.profile.picName,
      email: account.profile.email,
      nib: nib,
      environmentalDoc: doc,
    );
    account.profileCompleted = true;

    return ActionResult.success(
      'Profil perusahaan berhasil disimpan.',
      message: 'Profil perusahaan berhasil disimpan.',
    );
  }
}
