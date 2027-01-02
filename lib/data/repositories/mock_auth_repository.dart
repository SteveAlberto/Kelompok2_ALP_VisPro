import 'package:c_metric/data/repositories/auth_repository.dart';
import 'package:c_metric/data/repositories/mock_data_store.dart';
import 'package:c_metric/data/services/storage_service.dart';
import 'package:c_metric/domain/models/auth_session.dart';
import 'package:c_metric/domain/models/company_profile.dart';
import 'package:c_metric/domain/results/action_result.dart';

class MockAuthRepository implements AuthRepository {
  final MockDataStore store;
  final StorageService storageService;

  MockAuthRepository({
    required this.store,
    required this.storageService,
  });

  @override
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
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final cleanEmail = email.trim().toLowerCase();
    final cleanCompany = companyName.trim();
    final cleanSector = industrySector.trim();
    final cleanNib = nib.trim();
    final cleanAddress = companyAddress.trim();
    final cleanPostalCode = postalCode.trim();

    if (cleanCompany.isEmpty ||
        cleanSector.isEmpty ||
        cleanNib.isEmpty ||
        cleanAddress.isEmpty ||
        cleanPostalCode.isEmpty ||
        cleanEmail.isEmpty ||
        password.isEmpty ||
        passwordConfirm.isEmpty) {
      return ActionResult.failure('Lengkapi semua kolom wajib dulu ya.');
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(cleanEmail)) {
      return ActionResult.failure('Format email perusahaan belum valid.');
    }

    if (cleanNib.length != 13 || !RegExp(r'^\d{13}$').hasMatch(cleanNib)) {
      return ActionResult.failure(
        'Nomor NIB harus terdiri dari tepat 13 angka.',
      );
    }

    if (cleanPostalCode.length != 5 ||
        !RegExp(r'^\d{5}$').hasMatch(cleanPostalCode)) {
      return ActionResult.failure(
        'Kode pos harus terdiri dari tepat 5 angka.',
      );
    }

    final hasUpper = RegExp(r'[A-Z]').hasMatch(password);
    final hasDigit = RegExp(r'[0-9]').hasMatch(password);
    if (password.length < 8 || !hasUpper || !hasDigit) {
      return ActionResult.failure(
        'Kata sandi minimal 8 karakter dan wajib ada huruf besar serta angka.',
      );
    }

    if (password != passwordConfirm) {
      return ActionResult.failure('Konfirmasi kata sandi belum sama.');
    }

    if (store.accounts.containsKey(cleanEmail)) {
      return ActionResult.failure('Email ini sudah terdaftar. Silakan masuk.');
    }

    store.accounts[cleanEmail] = MockAccountRecord(
      email: cleanEmail,
      password: password,
      profileCompleted: false,
      changeVsPreviousYearPercent: null,
      profile: CompanyProfile(
        companyName: cleanCompany,
        industrySector: cleanSector,
        nib: cleanNib,
        companyAddress: cleanAddress,
        postalCode: cleanPostalCode,
        email: cleanEmail,
      ),
      items: [],
      categoryStatuses: {},
    );

    return ActionResult.success(
      'Pendaftaran berhasil. Silakan masuk dengan akun barumu.',
      message: 'Pendaftaran berhasil. Silakan masuk dengan akun barumu.',
    );
  }

  @override
  Future<ActionResult<AuthSession>> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final cleanEmail = email.trim().toLowerCase();

    if (cleanEmail.isEmpty) {
      return ActionResult.failure('Masukkan email resmi perusahaan dulu ya.');
    }
    if (password.isEmpty) {
      return ActionResult.failure('Masukkan kata sandi dulu ya.');
    }

    final account = store.accounts[cleanEmail];
    if (account == null || account.password != password) {
      return ActionResult.failure('Email atau kata sandi belum cocok.');
    }

    final token = store.createTokenForEmail(cleanEmail);
    final session = AuthSession(
      authKey: token,
      companyName: account.profile.companyName,
      profileCompleted: account.profileCompleted,
    );

    await storageService.saveSession(session);
    return ActionResult.success(session);
  }

  @override
  Future<ActionResult<void>> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    store.clearActiveAccount();
    await storageService.clearSession();
    return ActionResult.success(null, message: 'Berhasil keluar dari akun.');
  }

  @override
  Future<AuthSession?> getSavedSession() async {
    final session = await storageService.loadSession();
    if (session == null) {
      return null;
    }
    final account = await store.resolveActiveAccount();
    if (account == null) {
      await storageService.clearSession();
      return null;
    }
    return session.copyWith(
      companyName: account.profile.companyName,
      profileCompleted: account.profileCompleted,
    );
  }

  @override
  Future<void> markProfileCompleted({String? companyName}) async {
    final account = await store.resolveActiveAccount();
    if (account != null) {
      account.profileCompleted = true;
      if (companyName != null && companyName.trim().isNotEmpty) {
        account.profile = account.profile.copyWith(
          companyName: companyName.trim(),
        );
      }
    }
    await storageService.updateProfileCompleted(
      true,
      companyName: companyName?.trim(),
    );
  }
}
