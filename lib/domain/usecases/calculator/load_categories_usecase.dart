import 'package:c_metric/data/repositories/emission_repository.dart';
import 'package:c_metric/domain/models/category_summary.dart';
import 'package:c_metric/domain/models/emission_category.dart';
import 'package:c_metric/domain/models/emission_item.dart';
import 'package:c_metric/domain/results/action_result.dart';
import 'package:c_metric/domain/rules/emission_rules.dart';

class LoadCategoriesUseCase {
  final EmissionRepository emissionRepository;

  const LoadCategoriesUseCase({required this.emissionRepository});

  Future<ActionResult<CategorySummaryResponse>> call({required int year}) async {
    if (!EmissionRules.isValidYear(year)) {
      return ActionResult.failure('Tahun laporan yang dipilih tidak valid.');
    }
    return emissionRepository.getCategorySummary(year: year);
  }

  Future<ActionResult<List<EmissionCategory>>> getCategories({
    String scope = 'all',
  }) async {
    if (!EmissionRules.isValidScopeFilter(scope)) {
      return ActionResult.failure('Pilihan kelompok emisi tidak valid.');
    }
    return emissionRepository.getCategories(scope: scope);
  }

  Future<ActionResult<EmissionItemListResponse>> getItems({
    required int year,
    int? categoryId,
  }) async {
    if (!EmissionRules.isValidYear(year)) {
      return ActionResult.failure('Tahun laporan yang dipilih tidak valid.');
    }
    if (categoryId != null && (categoryId < 1 || categoryId > 15)) {
      return ActionResult.failure('Kategori yang dipilih tidak sesuai.');
    }
    return emissionRepository.getItems(year: year, categoryId: categoryId);
  }
}
