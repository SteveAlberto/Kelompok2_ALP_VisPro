import 'package:c_metric/domain/models/category_summary.dart';
import 'package:c_metric/domain/models/emission_category.dart';
import 'package:c_metric/domain/models/emission_factor.dart';
import 'package:c_metric/domain/models/emission_item.dart';
import 'package:c_metric/domain/models/estimate_result.dart';
import 'package:c_metric/domain/results/action_result.dart';

abstract class EmissionRepository {
  Future<ActionResult<List<EmissionCategory>>> getCategories({String scope = 'all'});

  Future<ActionResult<List<EmissionFactor>>> getFactors({int? categoryId});

  Future<ActionResult<CategorySummaryResponse>> getCategorySummary({
    required int year,
  });

  Future<ActionResult<String>> setCategoryStatus({
    required int categoryId,
    required int year,
    required String status,
  });

  Future<ActionResult<EmissionItemListResponse>> getItems({
    required int year,
    int? categoryId,
  });

  Future<ActionResult<EstimateResult>> estimateItem({
    required int categoryId,
    required String calculationMethod,
    required int factorId,
    required double quantity,
    Map<String, dynamic> details = const {},
  });

  Future<ActionResult<ItemMutationResult>> createItem({
    required int categoryId,
    required String name,
    required String calculationMethod,
    required int factorId,
    required double quantity,
    required String periodStart,
    required String periodEnd,
    String? dataSource,
    Map<String, dynamic> details = const {},
  });

  Future<ActionResult<ItemMutationResult>> updateItem({
    required int itemId,
    String? name,
    String? calculationMethod,
    int? factorId,
    double? quantity,
    String? periodStart,
    String? periodEnd,
    String? dataSource,
    Map<String, dynamic>? details,
  });

  Future<ActionResult<ItemMutationResult>> deleteItem({
    required int itemId,
  });
}
