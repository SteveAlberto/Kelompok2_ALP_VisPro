import 'package:c_metric/data/repositories/emission_repository.dart';
import 'package:c_metric/domain/results/action_result.dart';
import 'package:c_metric/domain/rules/emission_rules.dart';

class SetCategoryStatusUseCase {
  final EmissionRepository emissionRepository;

  const SetCategoryStatusUseCase({required this.emissionRepository});

  Future<ActionResult<String>> call({
    required int categoryId,
    required int year,
    required String status,
    int? currentItemsCount,
  }) async {
    final error = EmissionRules.validateCategoryStatus(
      categoryId: categoryId,
      year: year,
      status: status,
      itemsCount: currentItemsCount,
    );
    if (error != null) {
      return ActionResult.failure(error);
    }

    return emissionRepository.setCategoryStatus(
      categoryId: categoryId,
      year: year,
      status: status,
    );
  }
}
