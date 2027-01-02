import 'package:c_metric/data/repositories/emission_repository.dart';
import 'package:c_metric/data/services/api_client.dart';
import 'package:c_metric/data/services/storage_service.dart';
import 'package:c_metric/domain/models/category_summary.dart';
import 'package:c_metric/domain/models/emission_category.dart';
import 'package:c_metric/domain/models/emission_factor.dart';
import 'package:c_metric/domain/models/emission_item.dart';
import 'package:c_metric/domain/models/estimate_result.dart';
import 'package:c_metric/domain/results/action_result.dart';

class RemoteEmissionRepository implements EmissionRepository {
  final ApiClient apiClient;
  final StorageService storageService;

  RemoteEmissionRepository({
    required this.apiClient,
    required this.storageService,
  });

  @override
  Future<ActionResult<List<EmissionCategory>>> getCategories({
    String scope = 'all',
  }) async {
    if (scope != 'all' && scope != '1' && scope != '2' && scope != '3') {
      return ActionResult.failure('Pilihan kelompok emisi tidak valid.');
    }

    final cached = await storageService.loadCategoriesCache();
    if (cached != null && cached.isNotEmpty) {
      final categories = cached.map(EmissionCategory.fromJson).toList();
      if (scope == 'all') {
        return ActionResult.success(categories);
      }
      final parsedScope = int.parse(scope);
      return ActionResult.success(
        categories.where((item) => item.scope == parsedScope).toList(),
      );
    }

    final response = await apiClient.get(
      'api/categories/',
      queryParameters: {'scope': scope},
      requiresAuth: true,
    );

    if (!response.isSuccess) {
      return ActionResult.failure(
        response.errorMessage,
        isUnauthorized: response.isUnauthorized,
      );
    }

    final rawList = (response.body['categories'] as List<dynamic>?) ?? const [];
    final rawMaps = rawList.whereType<Map<String, dynamic>>().toList();
    if (scope == 'all' && rawMaps.isNotEmpty) {
      await storageService.saveCategoriesList(rawMaps);
    }

    final categories = rawMaps.map(EmissionCategory.fromJson).toList();
    return ActionResult.success(categories);
  }

  @override
  Future<ActionResult<List<EmissionFactor>>> getFactors({
    int? categoryId,
  }) async {
    final response = await apiClient.get(
      'api/factors/',
      queryParameters: {
        'category_id': categoryId != null ? '$categoryId' : 'all',
      },
      requiresAuth: true,
    );

    if (!response.isSuccess) {
      return ActionResult.failure(
        response.errorMessage,
        isUnauthorized: response.isUnauthorized,
      );
    }

    final rawList = (response.body['factors'] as List<dynamic>?) ?? const [];
    final factors = rawList
        .whereType<Map<String, dynamic>>()
        .map(EmissionFactor.fromJson)
        .toList();
    return ActionResult.success(factors);
  }

  @override
  Future<ActionResult<CategorySummaryResponse>> getCategorySummary({
    required int year,
  }) async {
    final response = await apiClient.get(
      'api/categories/summary/',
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
      CategorySummaryResponse.fromJson(response.body),
    );
  }

  @override
  Future<ActionResult<String>> setCategoryStatus({
    required int categoryId,
    required int year,
    required String status,
  }) async {
    final response = await apiClient.patch(
      'api/categories/$categoryId/status/',
      body: {
        'year': year,
        'status': status,
      },
      requiresAuth: true,
    );

    if (!response.isSuccess) {
      return ActionResult.failure(
        response.errorMessage,
        isUnauthorized: response.isUnauthorized,
      );
    }

    const successMessage = 'Status kategori berhasil diperbarui.';
    return ActionResult.success(
      successMessage,
      message: successMessage,
    );
  }

  @override
  Future<ActionResult<EmissionItemListResponse>> getItems({
    required int year,
    int? categoryId,
  }) async {
    final response = await apiClient.get(
      'api/items/',
      queryParameters: {
        'year': '$year',
        'category_id': categoryId != null ? '$categoryId' : 'all',
      },
      requiresAuth: true,
    );

    if (!response.isSuccess) {
      return ActionResult.failure(
        response.errorMessage,
        isUnauthorized: response.isUnauthorized,
      );
    }

    return ActionResult.success(
      EmissionItemListResponse.fromJson(response.body),
    );
  }

  @override
  Future<ActionResult<EstimateResult>> estimateItem({
    required int categoryId,
    required String calculationMethod,
    required int factorId,
    required double quantity,
    Map<String, dynamic> details = const {},
  }) async {
    final response = await apiClient.post(
      'api/items/estimate/',
      body: {
        'category_id': categoryId,
        'calculation_method': calculationMethod,
        'factor_id': factorId,
        'quantity': quantity,
        'details': details,
      },
      requiresAuth: true,
    );

    if (!response.isSuccess) {
      return ActionResult.failure(
        response.errorMessage,
        isUnauthorized: response.isUnauthorized,
      );
    }

    return ActionResult.success(
      EstimateResult.fromJson(response.body),
    );
  }

  @override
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
  }) async {
    final trimmedDataSource = (dataSource ?? '').trim();
    final response = await apiClient.post(
      'api/items/',
      body: {
        'category_id': categoryId,
        'name': name.trim(),
        'calculation_method': calculationMethod,
        'factor_id': factorId,
        'quantity': quantity,
        'period_start': periodStart.trim(),
        'period_end': periodEnd.trim(),
        'data_source': trimmedDataSource.isEmpty ? null : trimmedDataSource,
        'details': details,
      },
      requiresAuth: true,
    );

    if (!response.isSuccess) {
      return ActionResult.failure(
        response.errorMessage,
        isUnauthorized: response.isUnauthorized,
      );
    }

    return ActionResult.success(
      ItemMutationResult.fromJson(response.body),
      message: 'Data emisi berhasil ditambahkan.',
    );
  }

  @override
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
  }) async {
    final body = <String, dynamic>{};
    if (name != null) {
      body['name'] = name.trim();
    }
    if (calculationMethod != null) {
      body['calculation_method'] = calculationMethod;
    }
    if (factorId != null) {
      body['factor_id'] = factorId;
    }
    if (quantity != null) {
      body['quantity'] = quantity;
    }
    if (periodStart != null) {
      body['period_start'] = periodStart.trim();
    }
    if (periodEnd != null) {
      body['period_end'] = periodEnd.trim();
    }
    if (dataSource != null) {
      final trimmedDataSource = dataSource.trim();
      body['data_source'] =
          trimmedDataSource.isEmpty ? null : trimmedDataSource;
    }
    if (details != null) {
      body['details'] = details;
    }

    final response = await apiClient.patch(
      'api/items/$itemId/',
      body: body,
      requiresAuth: true,
    );

    if (!response.isSuccess) {
      return ActionResult.failure(
        response.errorMessage,
        isUnauthorized: response.isUnauthorized,
      );
    }

    return ActionResult.success(
      ItemMutationResult.fromJson(response.body),
      message: 'Perubahan data berhasil disimpan.',
    );
  }

  @override
  Future<ActionResult<ItemMutationResult>> deleteItem({
    required int itemId,
  }) async {
    final response = await apiClient.delete(
      'api/items/$itemId/',
      requiresAuth: true,
    );

    if (!response.isSuccess) {
      return ActionResult.failure(
        response.errorMessage,
        isUnauthorized: response.isUnauthorized,
      );
    }

    return ActionResult.success(
      ItemMutationResult.fromJson(response.body),
      message: 'Data emisi berhasil dihapus.',
    );
  }
}
