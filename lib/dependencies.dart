import 'package:c_metric/app/app.dart';
import 'package:c_metric/app/app_config.dart';
import 'package:c_metric/data/repositories/auth_repository.dart';
import 'package:c_metric/data/repositories/dashboard_repository.dart';
import 'package:c_metric/data/repositories/emission_repository.dart';
import 'package:c_metric/data/repositories/mock_auth_repository.dart';
import 'package:c_metric/data/repositories/mock_dashboard_repository.dart';
import 'package:c_metric/data/repositories/mock_data_store.dart';
import 'package:c_metric/data/repositories/mock_emission_repository.dart';
import 'package:c_metric/data/repositories/mock_profile_repository.dart';
import 'package:c_metric/data/repositories/profile_repository.dart';
import 'package:c_metric/data/repositories/remote_auth_repository.dart';
import 'package:c_metric/data/repositories/remote_dashboard_repository.dart';
import 'package:c_metric/data/repositories/remote_emission_repository.dart';
import 'package:c_metric/data/repositories/remote_profile_repository.dart';
import 'package:c_metric/data/services/api_client.dart';
import 'package:c_metric/data/services/storage_service.dart';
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

class Dependencies {
  final StorageService storageService;
  final ApiClient apiClient;
  final AuthRepository authRepository;
  final ProfileRepository profileRepository;
  final EmissionRepository emissionRepository;
  final DashboardRepository dashboardRepository;
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final LogoutUseCase logoutUseCase;
  final CheckSessionUseCase checkSessionUseCase;
  final GetProfileUseCase getProfileUseCase;
  final SaveProfileUseCase saveProfileUseCase;
  final LoadCategoriesUseCase loadCategoriesUseCase;
  final LoadFactorsUseCase loadFactorsUseCase;
  final EstimateItemUseCase estimateItemUseCase;
  final SaveItemUseCase saveItemUseCase;
  final DeleteItemUseCase deleteItemUseCase;
  final SetCategoryStatusUseCase setCategoryStatusUseCase;
  final LoadDashboardUseCase loadDashboardUseCase;
  final LoadRecommendationsUseCase loadRecommendationsUseCase;
  final SessionController sessionController;

  Dependencies._({
    required this.storageService,
    required this.apiClient,
    required this.authRepository,
    required this.profileRepository,
    required this.emissionRepository,
    required this.dashboardRepository,
    required this.loginUseCase,
    required this.registerUseCase,
    required this.logoutUseCase,
    required this.checkSessionUseCase,
    required this.getProfileUseCase,
    required this.saveProfileUseCase,
    required this.loadCategoriesUseCase,
    required this.loadFactorsUseCase,
    required this.estimateItemUseCase,
    required this.saveItemUseCase,
    required this.deleteItemUseCase,
    required this.setCategoryStatusUseCase,
    required this.loadDashboardUseCase,
    required this.loadRecommendationsUseCase,
    required this.sessionController,
  });

  factory Dependencies.create({bool useMock = AppConfig.useMock}) {
    final storageService = StorageService();
    final apiClient = ApiClient(
      baseUrl: AppConfig.baseUrl,
      apiKey: AppConfig.apiKey,
      storageService: storageService,
    );

    final AuthRepository authRepository;
    final ProfileRepository profileRepository;
    final EmissionRepository emissionRepository;
    final DashboardRepository dashboardRepository;

    if (useMock) {
      final mockStore = MockDataStore(storageService: storageService);
      authRepository = MockAuthRepository(
        store: mockStore,
        storageService: storageService,
      );
      profileRepository = MockProfileRepository(store: mockStore);
      emissionRepository = MockEmissionRepository(store: mockStore);
      dashboardRepository = MockDashboardRepository(store: mockStore);
    } else {
      authRepository = RemoteAuthRepository(
        apiClient: apiClient,
        storageService: storageService,
      );
      profileRepository = RemoteProfileRepository(
        apiClient: apiClient,
        storageService: storageService,
      );
      emissionRepository = RemoteEmissionRepository(
        apiClient: apiClient,
        storageService: storageService,
      );
      dashboardRepository = RemoteDashboardRepository(
        apiClient: apiClient,
      );
    }

    final loginUseCase = LoginUseCase(authRepository: authRepository);
    final registerUseCase = RegisterUseCase(authRepository: authRepository);
    final logoutUseCase = LogoutUseCase(authRepository: authRepository);
    final checkSessionUseCase = CheckSessionUseCase(
      authRepository: authRepository,
    );
    final getProfileUseCase = GetProfileUseCase(
      profileRepository: profileRepository,
    );
    final saveProfileUseCase = SaveProfileUseCase(
      profileRepository: profileRepository,
      authRepository: authRepository,
    );
    final loadCategoriesUseCase = LoadCategoriesUseCase(
      emissionRepository: emissionRepository,
    );
    final loadFactorsUseCase = LoadFactorsUseCase(
      emissionRepository: emissionRepository,
    );
    final estimateItemUseCase = EstimateItemUseCase(
      emissionRepository: emissionRepository,
    );
    final saveItemUseCase = SaveItemUseCase(
      emissionRepository: emissionRepository,
    );
    final deleteItemUseCase = DeleteItemUseCase(
      emissionRepository: emissionRepository,
    );
    final setCategoryStatusUseCase = SetCategoryStatusUseCase(
      emissionRepository: emissionRepository,
    );
    final loadDashboardUseCase = LoadDashboardUseCase(
      dashboardRepository: dashboardRepository,
    );
    final loadRecommendationsUseCase = LoadRecommendationsUseCase(
      dashboardRepository: dashboardRepository,
    );

    final sessionController = SessionController(
      authRepository: authRepository,
    );

    apiClient.onSessionExpired = () {
      sessionController.handleUnauthorized();
    };

    return Dependencies._(
      storageService: storageService,
      apiClient: apiClient,
      authRepository: authRepository,
      profileRepository: profileRepository,
      emissionRepository: emissionRepository,
      dashboardRepository: dashboardRepository,
      loginUseCase: loginUseCase,
      registerUseCase: registerUseCase,
      logoutUseCase: logoutUseCase,
      checkSessionUseCase: checkSessionUseCase,
      getProfileUseCase: getProfileUseCase,
      saveProfileUseCase: saveProfileUseCase,
      loadCategoriesUseCase: loadCategoriesUseCase,
      loadFactorsUseCase: loadFactorsUseCase,
      estimateItemUseCase: estimateItemUseCase,
      saveItemUseCase: saveItemUseCase,
      deleteItemUseCase: deleteItemUseCase,
      setCategoryStatusUseCase: setCategoryStatusUseCase,
      loadDashboardUseCase: loadDashboardUseCase,
      loadRecommendationsUseCase: loadRecommendationsUseCase,
      sessionController: sessionController,
    );
  }
}
