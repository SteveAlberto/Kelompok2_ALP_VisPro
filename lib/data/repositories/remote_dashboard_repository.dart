import 'package:c_metric/data/repositories/dashboard_repository.dart';
import 'package:c_metric/data/services/api_client.dart';
import 'package:c_metric/domain/models/dashboard_data.dart';
import 'package:c_metric/domain/models/recommendation.dart';
import 'package:c_metric/domain/results/action_result.dart';

class RemoteDashboardRepository implements DashboardRepository {
  final ApiClient apiClient;

  RemoteDashboardRepository({required this.apiClient});

  @override
  Future<ActionResult<DashboardData>> getDashboard({required int year}) async {
    final response = await apiClient.get(
      'api/dashboard/',
      queryParameters: {'year': '$year'},
      requiresAuth: true,
    );

    if (!response.isSuccess) {
      return ActionResult.failure(
        response.errorMessage,
        isUnauthorized: response.isUnauthorized,
      );
    }

    return ActionResult.success(
      DashboardData.fromJson(response.body),
    );
  }

  @override
  Future<ActionResult<RecommendationListResponse>> getRecommendations({
    int? year,
    String scope = 'all',
  }) async {
    final queryParameters = <String, String>{
      'scope': scope,
    };
    if (year != null) {
      queryParameters['year'] = '$year';
    }

    final response = await apiClient.get(
      'api/recommendations/',
      queryParameters: queryParameters,
      requiresAuth: true,
    );

    if (!response.isSuccess) {
      return ActionResult.failure(
        response.errorMessage,
        isUnauthorized: response.isUnauthorized,
      );
    }

    return ActionResult.success(
      RecommendationListResponse.fromJson(response.body),
    );
  }
}
