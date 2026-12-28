import 'package:c_metric/domain/models/dashboard_data.dart';
import 'package:c_metric/domain/models/recommendation.dart';
import 'package:c_metric/domain/results/action_result.dart';

abstract class DashboardRepository {
  Future<ActionResult<DashboardData>> getDashboard({required int year});

  Future<ActionResult<RecommendationListResponse>> getRecommendations({
    int? year,
    String scope = 'all',
  });
}
