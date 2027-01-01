import 'package:c_metric/data/repositories/emission_repository.dart';
import 'package:c_metric/domain/models/emission_item.dart';
import 'package:c_metric/domain/results/action_result.dart';
import 'package:c_metric/domain/rules/emission_rules.dart';

class SaveItemUseCase {
  final EmissionRepository emissionRepository;

  const SaveItemUseCase({required this.emissionRepository});

  Future<ActionResult<ItemMutationResult>> call({
    int? itemId,
    required int categoryId,
    required String name,
    required String calculationMethod,
    required int factorId,
    required double quantity,
    required String periodStart,
    required String periodEnd,
    String? dataSource,
    Map<String, dynamic> details = const {},
  }) async {
    final error = EmissionRules.validateItemInput(
      categoryId: categoryId,
      name: name,
      calculationMethod: calculationMethod,
      factorId: factorId,
      quantity: quantity,
      periodStart: periodStart,
      periodEnd: periodEnd,
      details: details,
    );
    if (error != null) {
      return ActionResult.failure(error);
    }

    if (itemId == null) {
      return emissionRepository.createItem(
        categoryId: categoryId,
        name: name.trim(),
        calculationMethod: calculationMethod,
        factorId: factorId,
        quantity: quantity,
        periodStart: periodStart.trim(),
        periodEnd: periodEnd.trim(),
        dataSource: dataSource?.trim(),
        details: details,
      );
    }

    return emissionRepository.updateItem(
      itemId: itemId,
      name: name.trim(),
      calculationMethod: calculationMethod,
      factorId: factorId,
      quantity: quantity,
      periodStart: periodStart.trim(),
      periodEnd: periodEnd.trim(),
      dataSource: dataSource?.trim(),
      details: details,
    );
  }
}
