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
import 'package:c_metric/data/services/api_client.dart';
import 'package:c_metric/data/services/storage_service.dart';

class Dependencies {
  final StorageService storageService;
  final ApiClient apiClient;
  final AuthRepository authRepository;
  final ProfileRepository profileRepository;
  final EmissionRepository emissionRepository;
  final DashboardRepository dashboardRepository;
  final SessionController sessionController;

  Dependencies._({
    required this.storageService,
    required this.apiClient,
    required this.authRepository,
    required this.profileRepository,
    required this.emissionRepository,
    required this.dashboardRepository,
    required this.sessionController,
  });

  factory Dependencies.create({bool useMock = AppConfig.useMock}) {
    final storageService = StorageService();
    final apiClient = ApiClient(
      baseUrl: AppConfig.baseUrl,
      apiKey: AppConfig.apiKey,
      storageService: storageService,
    );

    final mockStore = MockDataStore(storageService: storageService);
    final authRepository = MockAuthRepository(
      store: mockStore,
      storageService: storageService,
    );
    final profileRepository = MockProfileRepository(store: mockStore);
    final emissionRepository = MockEmissionRepository(store: mockStore);
    final dashboardRepository = MockDashboardRepository(store: mockStore);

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
      sessionController: sessionController,
    );
  }
}
