import 'package:c_metric/data/repositories/dashboard_repository.dart';
import 'package:c_metric/domain/models/dashboard_data.dart';
import 'package:c_metric/domain/results/action_result.dart';
import 'package:c_metric/domain/rules/emission_rules.dart';

class LoadDashboardUseCase {
  final DashboardRepository dashboardRepository;

  const LoadDashboardUseCase({required this.dashboardRepository});

  Future<ActionResult<DashboardData>> call({required int year}) async {
    if (!EmissionRules.isValidYear(year)) {
      return ActionResult.failure('Tahun laporan yang dipilih tidak valid.');
    }
    return dashboardRepository.getDashboard(year: year);
  }
}
