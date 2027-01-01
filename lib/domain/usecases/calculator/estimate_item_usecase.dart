import 'package:c_metric/data/repositories/emission_repository.dart';
import 'package:c_metric/domain/models/estimate_result.dart';
import 'package:c_metric/domain/results/action_result.dart';
import 'package:c_metric/domain/rules/emission_rules.dart';

class EstimateItemUseCase {
  final EmissionRepository emissionRepository;

  const EstimateItemUseCase({required this.emissionRepository});

  Future<ActionResult<EstimateResult>> call({
    required int categoryId,
    required String calculationMethod,
    required int factorId,
    required double quantity,
    Map<String, dynamic> details = const {},
  }) async {
    final error = EmissionRules.validateEstimateInput(
      categoryId: categoryId,
      calculationMethod: calculationMethod,
      factorId: factorId,
      quantity: quantity,
      details: details,
    );
    if (error != null) {
      return ActionResult.failure(error);
    }

    return emissionRepository.estimateItem(
      categoryId: categoryId,
      calculationMethod: calculationMethod,
      factorId: factorId,
      quantity: quantity,
      details: details,
    );
  }
}
