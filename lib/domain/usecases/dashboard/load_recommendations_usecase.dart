import 'package:c_metric/data/repositories/dashboard_repository.dart';
import 'package:c_metric/domain/models/recommendation.dart';
import 'package:c_metric/domain/results/action_result.dart';
import 'package:c_metric/domain/rules/emission_rules.dart';

class LoadRecommendationsUseCase {
  final DashboardRepository dashboardRepository;

  const LoadRecommendationsUseCase({required this.dashboardRepository});

  Future<ActionResult<RecommendationListResponse>> call({
    int? year,
    String scope = 'all',
  }) async {
    if (year != null && !EmissionRules.isValidYear(year)) {
      return ActionResult.failure('Tahun laporan yang dipilih tidak valid.');
    }
    if (!EmissionRules.isValidScopeFilter(scope)) {
      return ActionResult.failure('Pilihan kelompok emisi tidak valid.');
    }
    return dashboardRepository.getRecommendations(
      year: year,
      scope: scope,
    );
  }
}
