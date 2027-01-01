import 'package:c_metric/data/repositories/mock_auth_repository.dart';
import 'package:c_metric/data/repositories/mock_dashboard_repository.dart';
import 'package:c_metric/data/repositories/mock_data_store.dart';
import 'package:c_metric/data/repositories/mock_emission_repository.dart';
import 'package:c_metric/data/repositories/mock_profile_repository.dart';
import 'package:c_metric/data/services/storage_service.dart';
import 'package:c_metric/domain/models/company_profile.dart';
import 'package:c_metric/domain/rules/emission_rules.dart';
import 'package:c_metric/domain/usecases/auth/check_session_usecase.dart';
import 'package:c_metric/domain/usecases/auth/login_usecase.dart';
import 'package:c_metric/domain/usecases/auth/logout_usecase.dart';
import 'package:c_metric/domain/usecases/auth/register_usecase.dart';
import 'package:c_metric/domain/usecases/calculator/delete_item_usecase.dart';
import 'package:c_metric/domain/usecases/calculator/estimate_item_usecase.dart';
import 'package:c_metric/domain/usecases/calculator/load_categories_usecase.dart';
import 'package:c_metric/domain/usecases/calculator/load_factors_usecase.dart';
import 'package:c_metric/domain/usecases/calculator/save_item_usecase.dart';
import 'package:c_metric/domain/usecases/calculator/set_category_status_usecase.dart';
import 'package:c_metric/domain/usecases/dashboard/load_dashboard_usecase.dart';
import 'package:c_metric/domain/usecases/dashboard/load_recommendations_usecase.dart';
import 'package:c_metric/domain/usecases/profile/get_profile_usecase.dart';
import 'package:c_metric/domain/usecases/profile/save_profile_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('EmissionRules', () {
    test('validates register, nib, postal code, and password rules', () {
      expect(
        EmissionRules.validateRegister(
          companyName: '',
          industrySector: 'Industri Kimia',
          nib: '1234567890123',
          companyAddress: 'Jl. A',
          postalCode: '17530',
          email: 'a@b.com',
          password: 'Password1',
          passwordConfirm: 'Password1',
        ),
        isNotNull,
      );

      expect(
        EmissionRules.validateRegister(
          companyName: 'PT A',
          industrySector: 'Industri Kimia',
          nib: '12345',
          companyAddress: 'Jl. A',
          postalCode: '17530',
          email: 'a@b.com',
          password: 'Password1',
          passwordConfirm: 'Password1',
        ),
        'Nomor NIB harus terdiri dari tepat 13 angka.',
      );

      expect(
        EmissionRules.validateRegister(
          companyName: 'PT A',
          industrySector: 'Industri Kimia',
          nib: '1234567890123',
          companyAddress: 'Jl. A',
          postalCode: '175',
          email: 'a@b.com',
          password: 'Password1',
          passwordConfirm: 'Password1',
        ),
        'Kode pos harus terdiri dari tepat 5 angka.',
      );

      expect(
        EmissionRules.validateRegister(
          companyName: 'PT A',
          industrySector: 'Industri Kimia',
          nib: '1234567890123',
          companyAddress: 'Jl. A',
          postalCode: '17530',
          email: 'a@b.com',
          password: 'password1',
          passwordConfirm: 'password1',
        ),
        'Kata sandi minimal 8 karakter dan wajib ada huruf besar serta angka.',
      );

      expect(
        EmissionRules.validateRegister(
          companyName: 'PT A',
          industrySector: 'Industri Kimia',
          nib: '1234567890123',
          companyAddress: 'Jl. A',
          postalCode: '17530',
          email: 'a@b.com',
          password: 'Password1',
          passwordConfirm: 'Password2',
        ),
        'Konfirmasi kata sandi belum sama.',
      );

      expect(
        EmissionRules.validateRegister(
          companyName: 'PT A',
          industrySector: 'Industri Kimia',
          nib: '1234567890123',
          companyAddress: 'Jl. A',
          postalCode: '17530',
          email: 'a@b.com',
          password: 'Password1',
          passwordConfirm: 'Password1',
        ),
        isNull,
      );
    });

    test('validates period range, estimate details, and category status rules', () {
      expect(EmissionRules.validatePeriodRange('2026-03', '2026-02'), isNotNull);
      expect(EmissionRules.validatePeriodRange('2026-03', '2027-01'), isNotNull);
      expect(EmissionRules.validatePeriodRange('2026-01', '2026-12'), isNull);

      expect(
        EmissionRules.validateEstimateInput(
          categoryId: 2,
          calculationMethod: 'estimate',
          factorId: 3,
          quantity: 0,
          details: const {},
        ),
        'Kategori ini memakai pengisian jumlah langsung.',
      );

      expect(
        EmissionRules.validateEstimateInput(
          categoryId: 12,
          calculationMethod: 'estimate',
          factorId: 36,
          quantity: 0,
          details: const {'load_ton': 10},
        ),
        'Lengkapi rincian perhitungan perkiraan terlebih dulu.',
      );

      expect(
        EmissionRules.validateEstimateInput(
          categoryId: 12,
          calculationMethod: 'estimate',
          factorId: 36,
          quantity: 0,
          details: const {'load_ton': 10, 'distance_km': 200},
        ),
        isNull,
      );

      expect(
        EmissionRules.validateCategoryStatus(
          categoryId: 1,
          year: 2026,
          status: 'recorded',
          itemsCount: 0,
        ),
        'Tambahkan minimal 1 data dulu sebelum menyimpan kategori.',
      );

      expect(
        EmissionRules.validateCategoryStatus(
          categoryId: 1,
          year: 2026,
          status: 'not_relevant',
          itemsCount: 1,
        ),
        'Hapus semua data di kategori ini dulu sebelum menandainya tidak dipakai.',
      );
    });
  });

  group('14 UseCases integration with Mock repositories', () {
    late StorageService storageService;
    late MockDataStore store;
    late MockAuthRepository authRepo;
    late MockProfileRepository profileRepo;
    late MockEmissionRepository emissionRepo;
    late MockDashboardRepository dashboardRepo;

    late RegisterUseCase registerUseCase;
    late LoginUseCase loginUseCase;
    late LogoutUseCase logoutUseCase;
    late CheckSessionUseCase checkSessionUseCase;
    late GetProfileUseCase getProfileUseCase;
    late SaveProfileUseCase saveProfileUseCase;
    late LoadCategoriesUseCase loadCategoriesUseCase;
    late LoadFactorsUseCase loadFactorsUseCase;
    late EstimateItemUseCase estimateItemUseCase;
    late SaveItemUseCase saveItemUseCase;
    late DeleteItemUseCase deleteItemUseCase;
    late SetCategoryStatusUseCase setCategoryStatusUseCase;
    late LoadDashboardUseCase loadDashboardUseCase;
    late LoadRecommendationsUseCase loadRecommendationsUseCase;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      storageService = StorageService();
      store = MockDataStore(storageService: storageService);
      authRepo = MockAuthRepository(
        store: store,
        storageService: storageService,
      );
      profileRepo = MockProfileRepository(store: store);
      emissionRepo = MockEmissionRepository(store: store);
      dashboardRepo = MockDashboardRepository(store: store);

      registerUseCase = RegisterUseCase(authRepository: authRepo);
      loginUseCase = LoginUseCase(authRepository: authRepo);
      logoutUseCase = LogoutUseCase(authRepository: authRepo);
      checkSessionUseCase = CheckSessionUseCase(authRepository: authRepo);
      getProfileUseCase = GetProfileUseCase(profileRepository: profileRepo);
      saveProfileUseCase = SaveProfileUseCase(
        profileRepository: profileRepo,
        authRepository: authRepo,
      );
      loadCategoriesUseCase = LoadCategoriesUseCase(
        emissionRepository: emissionRepo,
      );
      loadFactorsUseCase = LoadFactorsUseCase(
        emissionRepository: emissionRepo,
      );
      estimateItemUseCase = EstimateItemUseCase(
        emissionRepository: emissionRepo,
      );
      saveItemUseCase = SaveItemUseCase(emissionRepository: emissionRepo);
      deleteItemUseCase = DeleteItemUseCase(emissionRepository: emissionRepo);
      setCategoryStatusUseCase = SetCategoryStatusUseCase(
        emissionRepository: emissionRepo,
      );
      loadDashboardUseCase = LoadDashboardUseCase(
        dashboardRepository: dashboardRepo,
      );
      loadRecommendationsUseCase = LoadRecommendationsUseCase(
        dashboardRepository: dashboardRepo,
      );
    });

    test('company_new flow: register, login, complete profile, CRUD item, dashboard, recommendations', () async {
      final regRes = await registerUseCase(
        companyName: 'PT Baja Baru',
        industrySector: 'Industri Baja & Logam',
        nib: '1122334455667',
        companyAddress: 'Jl. Pelabuhan No. 5, Gresik',
        postalCode: '61121',
        email: 'baru@bajabaru.co.id',
        password: 'Password1',
        passwordConfirm: 'Password1',
      );
      expect(regRes.isSuccess, isTrue);

      final loginRes = await loginUseCase(
        email: 'andi.wijaya@sinarbajamandiri.co.id',
        password: 'SinarBaja2026',
      );
      expect(loginRes.isSuccess, isTrue);
      expect(loginRes.data!.profileCompleted, isFalse);

      final sessionCheck = await checkSessionUseCase();
      expect(sessionCheck, isNotNull);

      final profileRes = await getProfileUseCase();
      expect(profileRes.isSuccess, isTrue);
      expect(profileRes.data!.environmentalDoc, isNull);

      final saveProfRes = await saveProfileUseCase(
        CompanyProfile(
          companyName: profileRes.data!.companyName,
          industrySector: profileRes.data!.industrySector,
          nib: profileRes.data!.nib,
          companyAddress: profileRes.data!.companyAddress,
          postalCode: profileRes.data!.postalCode,
          email: profileRes.data!.email,
          environmentalDoc: 'UKL-UPL',
          province: 'Jawa Timur',
          industrialArea: 'Kawasan Industri Gresik',
        ),
      );
      expect(saveProfRes.isSuccess, isTrue);
      expect((await checkSessionUseCase())!.profileCompleted, isTrue);

      final emptyRecs = await loadRecommendationsUseCase(year: 2026);
      expect(emptyRecs.isSuccess, isTrue);
      expect(emptyRecs.data!.recommendations, isEmpty);

      final categories = await loadCategoriesUseCase.getCategories();
      expect(categories.data, hasLength(15));

      final factors = await loadFactorsUseCase(categoryId: 1);
      expect(factors.data, isNotEmpty);

      final estRes = await estimateItemUseCase(
        categoryId: 1,
        calculationMethod: 'actual',
        factorId: 1,
        quantity: 1000,
      );
      expect(estRes.isSuccess, isTrue);
      expect(estRes.data!.co2eTon, 2.31);

      final createRes = await saveItemUseCase(
        categoryId: 1,
        name: 'Mobil Operasional',
        calculationMethod: 'actual',
        factorId: 1,
        quantity: 1000,
        periodStart: '2026-01',
        periodEnd: '2026-12',
      );
      expect(createRes.isSuccess, isTrue);
      expect(createRes.data!.categoryStatus, 'draft');
      final itemId = createRes.data!.item!.itemId;

      final updateRes = await saveItemUseCase(
        itemId: itemId,
        categoryId: 1,
        name: 'Mobil Operasional Updated',
        calculationMethod: 'actual',
        factorId: 1,
        quantity: 2000,
        periodStart: '2026-01',
        periodEnd: '2026-12',
      );
      expect(updateRes.isSuccess, isTrue);
      expect(updateRes.data!.categoryCo2eTon, 4.62);

      final recordRes = await setCategoryStatusUseCase(
        categoryId: 1,
        year: 2026,
        status: 'recorded',
        currentItemsCount: 1,
      );
      expect(recordRes.isSuccess, isTrue);

      final summary = await loadCategoriesUseCase(year: 2026);
      expect(summary.data!.scope1.done, 1);

      final dashboard = await loadDashboardUseCase(year: 2026);
      expect(dashboard.isSuccess, isTrue);
      expect(dashboard.data!.totalCo2eTon, 4.62);
      expect(dashboard.data!.monthlyTrend, hasLength(12));

      final recs = await loadRecommendationsUseCase(year: 2026, scope: '1');
      expect(recs.isSuccess, isTrue);
      expect(recs.data!.recommendations, isNotEmpty);

      final deleteRes = await deleteItemUseCase(itemId: itemId);
      expect(deleteRes.isSuccess, isTrue);
      expect(deleteRes.data!.categoryStatus, 'not_started');

      final itemsAfterDelete = await loadCategoriesUseCase.getItems(
        year: 2026,
        categoryId: 1,
      );
      expect(itemsAfterDelete.data!.items, isEmpty);

      final logoutRes = await logoutUseCase();
      expect(logoutRes.isSuccess, isTrue);
      expect(await checkSessionUseCase(), isNull);
    });

    test('company_complete flow and estimate calculations for categories 1, 11, 12', () async {
      final loginRes = await loginUseCase(
        email: 'budi.santoso@nusantarakimia.co.id',
        password: 'Nusantara2026',
      );
      expect(loginRes.isSuccess, isTrue);
      expect(loginRes.data!.profileCompleted, isTrue);

      final dashboardRes = await loadDashboardUseCase(year: 2026);
      expect(dashboardRes.isSuccess, isTrue);
      expect(dashboardRes.data!.totalCo2eTon, greaterThan(0));
      expect(dashboardRes.data!.changeVsPreviousYearPercent, -6.4);
      expect(dashboardRes.data!.topSources, isNotEmpty);

      final est1 = await estimateItemUseCase(
        categoryId: 1,
        calculationMethod: 'estimate',
        factorId: 1,
        quantity: 0,
        details: const {'distance_km': 1000},
      );
      expect(est1.isSuccess, isTrue);
      expect(est1.data!.quantity, 120.0);
      expect(est1.data!.co2eTon, 0.28);

      final est11 = await estimateItemUseCase(
        categoryId: 11,
        calculationMethod: 'estimate',
        factorId: 31,
        quantity: 0,
        details: const {'spend_idr': 25000000},
      );
      expect(est11.isSuccess, isTrue);
      expect(est11.data!.quantity, 1.0);
      expect(est11.data!.co2eTon, 1.85);

      final est12 = await estimateItemUseCase(
        categoryId: 12,
        calculationMethod: 'estimate',
        factorId: 36,
        quantity: 0,
        details: const {'load_ton': 10, 'distance_km': 100},
      );
      expect(est12.isSuccess, isTrue);
      expect(est12.data!.quantity, 1000.0);
      expect(est12.data!.co2eTon, 0.13);
    });
  });
}
