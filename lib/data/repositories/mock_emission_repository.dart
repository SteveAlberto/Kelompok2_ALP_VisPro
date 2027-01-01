import 'package:c_metric/data/repositories/emission_repository.dart';
import 'package:c_metric/data/repositories/mock_data_store.dart';
import 'package:c_metric/domain/models/category_summary.dart';
import 'package:c_metric/domain/models/emission_category.dart';
import 'package:c_metric/domain/models/emission_factor.dart';
import 'package:c_metric/domain/models/emission_item.dart';
import 'package:c_metric/domain/models/estimate_result.dart';
import 'package:c_metric/domain/results/action_result.dart';
import 'package:c_metric/domain/rules/messages.dart';

class MockEmissionRepository implements EmissionRepository {
  final MockDataStore store;

  MockEmissionRepository({required this.store});

  @override
  Future<ActionResult<List<EmissionCategory>>> getCategories({
    String scope = 'all',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final account = await store.resolveActiveAccount();
    if (account == null) {
      return ActionResult.failure(
        AppMessages.sessionExpired,
        isUnauthorized: true,
      );
    }

    if (scope == 'all') {
      return ActionResult.success(
        List<EmissionCategory>.from(store.categories),
      );
    }
    final parsedScope = int.tryParse(scope);
    if (parsedScope == null || parsedScope < 1 || parsedScope > 3) {
      return ActionResult.failure('Pilihan kelompok emisi tidak valid.');
    }
    return ActionResult.success(
      store.categories.where((item) => item.scope == parsedScope).toList(),
    );
  }

  @override
  Future<ActionResult<List<EmissionFactor>>> getFactors({
    int? categoryId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final account = await store.resolveActiveAccount();
    if (account == null) {
      return ActionResult.failure(
        AppMessages.sessionExpired,
        isUnauthorized: true,
      );
    }

    if (categoryId == null) {
      return ActionResult.success(List<EmissionFactor>.from(store.factors));
    }
    if (categoryId < 1 || categoryId > 15) {
      return ActionResult.failure('Kategori yang dipilih tidak sesuai.');
    }
    return ActionResult.success(
      store.factors.where((item) => item.categoryId == categoryId).toList(),
    );
  }

  @override
  Future<ActionResult<CategorySummaryResponse>> getCategorySummary({
    required int year,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    final account = await store.resolveActiveAccount();
    if (account == null) {
      return ActionResult.failure(
        AppMessages.sessionExpired,
        isUnauthorized: true,
      );
    }
    if (!_isValidYear(year)) {
      return ActionResult.failure('Tahun laporan yang dipilih tidak valid.');
    }

    final summaries = <CategorySummaryItem>[];
    final doneCounts = <int, int>{1: 0, 2: 0, 3: 0};

    for (final category in store.categories) {
      final items = account.items
          .where(
            (item) =>
                item.categoryId == category.categoryId &&
                item.periodStart.startsWith('$year-'),
          )
          .toList();
      final totalCo2e = store.roundTwo(
        items.fold<double>(0, (sum, item) => sum + item.co2eTon),
      );
      final status = store.getCategoryStatus(account, category.categoryId, year);
      if (status == 'recorded' || status == 'not_relevant') {
        doneCounts[category.scope] = (doneCounts[category.scope] ?? 0) + 1;
      }

      summaries.add(
        CategorySummaryItem(
          categoryId: category.categoryId,
          scope: category.scope,
          name: category.name,
          status: status,
          itemsCount: items.length,
          co2eTon: totalCo2e,
        ),
      );
    }

    return ActionResult.success(
      CategorySummaryResponse(
        year: year,
        scope1: ScopeProgress(done: doneCounts[1] ?? 0, total: 5),
        scope2: ScopeProgress(done: doneCounts[2] ?? 0, total: 5),
        scope3: ScopeProgress(done: doneCounts[3] ?? 0, total: 5),
        categories: summaries,
      ),
    );
  }

  @override
  Future<ActionResult<String>> setCategoryStatus({
    required int categoryId,
    required int year,
    required String status,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    final account = await store.resolveActiveAccount();
    if (account == null) {
      return ActionResult.failure(
        AppMessages.sessionExpired,
        isUnauthorized: true,
      );
    }
    if (!_isValidYear(year)) {
      return ActionResult.failure('Tahun laporan yang dipilih tidak valid.');
    }
    if (store.findCategory(categoryId) == null) {
      return ActionResult.failure('Kategori tidak ditemukan.');
    }
    if (status != 'recorded' && status != 'not_relevant') {
      return ActionResult.failure('Status kategori yang dipilih tidak valid.');
    }

    final itemCount = account.items
        .where(
          (item) =>
              item.categoryId == categoryId &&
              item.periodStart.startsWith('$year-'),
        )
        .length;

    if (status == 'recorded' && itemCount == 0) {
      return ActionResult.failure(
        'Tambahkan minimal 1 data dulu sebelum menyimpan kategori.',
      );
    }
    if (status == 'not_relevant' && itemCount > 0) {
      return ActionResult.failure(
        'Hapus semua data di kategori ini dulu sebelum menandainya tidak dipakai.',
      );
    }

    account.categoryStatuses[store.statusKey(categoryId, year)] = status;
    return ActionResult.success(
      'Status kategori berhasil diperbarui.',
      message: 'Status kategori berhasil diperbarui.',
    );
  }

  @override
  Future<ActionResult<EmissionItemListResponse>> getItems({
    required int year,
    int? categoryId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 160));
    final account = await store.resolveActiveAccount();
    if (account == null) {
      return ActionResult.failure(
        AppMessages.sessionExpired,
        isUnauthorized: true,
      );
    }
    if (!_isValidYear(year)) {
      return ActionResult.failure('Tahun laporan yang dipilih tidak valid.');
    }
    if (categoryId != null && store.findCategory(categoryId) == null) {
      return ActionResult.failure('Kategori yang dipilih tidak sesuai.');
    }

    final filtered = account.items.where((item) {
      final matchesYear = item.periodStart.startsWith('$year-');
      final matchesCategory =
          categoryId == null || item.categoryId == categoryId;
      return matchesYear && matchesCategory;
    }).toList();

    final totalCo2e = store.roundTwo(
      filtered.fold<double>(0, (sum, item) => sum + item.co2eTon),
    );

    return ActionResult.success(
      EmissionItemListResponse(
        year: year,
        totalCo2eTon: totalCo2e,
        items: filtered,
      ),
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
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final account = await store.resolveActiveAccount();
    if (account == null) {
      return ActionResult.failure(
        AppMessages.sessionExpired,
        isUnauthorized: true,
      );
    }

    return _calculateEstimate(
      categoryId: categoryId,
      calculationMethod: calculationMethod,
      factorId: factorId,
      quantity: quantity,
      details: details,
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
    await Future<void>.delayed(const Duration(milliseconds: 220));
    final account = await store.resolveActiveAccount();
    if (account == null) {
      return ActionResult.failure(
        AppMessages.sessionExpired,
        isUnauthorized: true,
      );
    }
    if (name.trim().isEmpty) {
      return ActionResult.failure('Masukkan nama item dulu ya.');
    }
    final periodError = _validatePeriod(periodStart, periodEnd);
    if (periodError != null) {
      return ActionResult.failure(periodError);
    }

    final estimate = _calculateEstimate(
      categoryId: categoryId,
      calculationMethod: calculationMethod,
      factorId: factorId,
      quantity: quantity,
      details: details,
    );
    if (estimate.isFailure || estimate.data == null) {
      return ActionResult.failure(estimate.message);
    }

    final category = store.findCategory(categoryId)!;
    final factor = store.findFactor(factorId)!;
    final item = EmissionItem(
      itemId: store.allocateItemId(),
      categoryId: categoryId,
      scope: category.scope,
      name: name.trim(),
      calculationMethod: calculationMethod,
      factorId: factorId,
      factorName: factor.name,
      unit: factor.unit,
      quantity: estimate.data!.quantity,
      periodStart: periodStart.trim(),
      periodEnd: periodEnd.trim(),
      dataSource: (dataSource ?? '').trim().isEmpty ? null : dataSource!.trim(),
      details: Map<String, dynamic>.from(details),
      co2eTon: estimate.data!.co2eTon,
    );

    account.items.add(item);
    final year = int.tryParse(item.periodStart.substring(0, 4)) ?? 2026;
    account.categoryStatuses[store.statusKey(categoryId, year)] = 'draft';
    final categoryTotal = _sumCategoryYear(account, categoryId, year);

    return ActionResult.success(
      ItemMutationResult(
        item: item,
        categoryStatus: 'draft',
        categoryCo2eTon: categoryTotal,
      ),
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
    await Future<void>.delayed(const Duration(milliseconds: 220));
    final account = await store.resolveActiveAccount();
    if (account == null) {
      return ActionResult.failure(
        AppMessages.sessionExpired,
        isUnauthorized: true,
      );
    }

    final index = account.items.indexWhere((item) => item.itemId == itemId);
    if (index == -1) {
      return ActionResult.failure('Data tidak ditemukan atau sudah dihapus.');
    }

    final existing = account.items[index];
    final nextName = (name ?? existing.name).trim();
    if (nextName.isEmpty) {
      return ActionResult.failure('Masukkan nama item dulu ya.');
    }
    final nextMethod = calculationMethod ?? existing.calculationMethod;
    final nextFactorId = factorId ?? existing.factorId;
    final nextQuantity = quantity ?? existing.quantity;
    final nextStart = (periodStart ?? existing.periodStart).trim();
    final nextEnd = (periodEnd ?? existing.periodEnd).trim();
    final nextDetails = details ?? existing.details;

    final periodError = _validatePeriod(nextStart, nextEnd);
    if (periodError != null) {
      return ActionResult.failure(periodError);
    }

    final estimate = _calculateEstimate(
      categoryId: existing.categoryId,
      calculationMethod: nextMethod,
      factorId: nextFactorId,
      quantity: nextQuantity,
      details: nextDetails,
    );
    if (estimate.isFailure || estimate.data == null) {
      return ActionResult.failure(estimate.message);
    }

    final factor = store.findFactor(nextFactorId)!;
    final updated = existing.copyWith(
      name: nextName,
      calculationMethod: nextMethod,
      factorId: nextFactorId,
      factorName: factor.name,
      unit: factor.unit,
      quantity: estimate.data!.quantity,
      periodStart: nextStart,
      periodEnd: nextEnd,
      dataSource: dataSource == null
          ? existing.dataSource
          : dataSource.trim().isEmpty
              ? null
              : dataSource.trim(),
      clearDataSource: dataSource != null && dataSource.trim().isEmpty,
      details: Map<String, dynamic>.from(nextDetails),
      co2eTon: estimate.data!.co2eTon,
    );

    account.items[index] = updated;
    final oldYear = int.tryParse(existing.periodStart.substring(0, 4)) ?? 2026;
    final newYear = int.tryParse(nextStart.substring(0, 4)) ?? 2026;
    if (oldYear != newYear) {
      final oldRemaining = account.items
          .where(
            (item) =>
                item.categoryId == existing.categoryId &&
                item.periodStart.startsWith('$oldYear-'),
          )
          .length;
      account.categoryStatuses[store.statusKey(existing.categoryId, oldYear)] =
          oldRemaining > 0 ? 'draft' : 'not_started';
    }
    account.categoryStatuses[store.statusKey(existing.categoryId, newYear)] =
        'draft';
    final categoryTotal = _sumCategoryYear(
      account,
      existing.categoryId,
      newYear,
    );

    return ActionResult.success(
      ItemMutationResult(
        item: updated,
        categoryStatus: 'draft',
        categoryCo2eTon: categoryTotal,
      ),
      message: 'Perubahan data berhasil disimpan.',
    );
  }

  @override
  Future<ActionResult<ItemMutationResult>> deleteItem({
    required int itemId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final account = await store.resolveActiveAccount();
    if (account == null) {
      return ActionResult.failure(
        AppMessages.sessionExpired,
        isUnauthorized: true,
      );
    }

    final index = account.items.indexWhere((item) => item.itemId == itemId);
    if (index == -1) {
      return ActionResult.failure('Data tidak ditemukan atau sudah dihapus.');
    }

    final removed = account.items.removeAt(index);
    final year = int.tryParse(removed.periodStart.substring(0, 4)) ?? 2026;
    final remaining = account.items
        .where(
          (item) =>
              item.categoryId == removed.categoryId &&
              item.periodStart.startsWith('$year-'),
        )
        .length;
    final nextStatus = remaining > 0 ? 'draft' : 'not_started';
    account.categoryStatuses[store.statusKey(removed.categoryId, year)] =
        nextStatus;
    final categoryTotal = _sumCategoryYear(account, removed.categoryId, year);

    return ActionResult.success(
      ItemMutationResult(
        categoryStatus: nextStatus,
        categoryCo2eTon: categoryTotal,
      ),
      message: 'Data emisi berhasil dihapus.',
    );
  }

  ActionResult<EstimateResult> _calculateEstimate({
    required int categoryId,
    required String calculationMethod,
    required int factorId,
    required double quantity,
    required Map<String, dynamic> details,
  }) {
    final category = store.findCategory(categoryId);
    if (category == null) {
      return ActionResult.failure('Kategori yang dipilih tidak sesuai.');
    }
    final factor = store.findFactor(factorId);
    if (factor == null) {
      return ActionResult.failure(
        'Sumber faktor emisi yang dipilih tidak sesuai.',
      );
    }
    if (factor.categoryId != categoryId) {
      return ActionResult.failure(
        'Sumber faktor emisi tidak cocok dengan kategori ini.',
      );
    }
    if (calculationMethod != 'actual' && calculationMethod != 'estimate') {
      return ActionResult.failure('Pilih metode perhitungan yang tersedia.');
    }
    if (calculationMethod == 'estimate' && !category.supportsEstimate) {
      return ActionResult.failure(
        'Kategori ini memakai pengisian jumlah langsung.',
      );
    }

    double resolvedQuantity = quantity;
    if (calculationMethod == 'estimate') {
      final estimatedQty = store.resolveEstimateQuantity(
        categoryId: categoryId,
        details: details,
      );
      if (estimatedQty == null) {
        return ActionResult.failure(
          'Lengkapi rincian perhitungan perkiraan terlebih dulu.',
        );
      }
      resolvedQuantity = estimatedQty;
    } else if (resolvedQuantity <= 0) {
      return ActionResult.failure(
        'Jumlah aktivitas harus berupa angka lebih dari 0.',
      );
    }

    final co2eTon = store.calculateCo2eTon(resolvedQuantity, factor.factor);
    return ActionResult.success(
      EstimateResult(
        quantity: resolvedQuantity,
        unit: factor.unit,
        factor: factor.factor,
        co2eTon: co2eTon,
      ),
    );
  }

  double _sumCategoryYear(
    MockAccountRecord account,
    int categoryId,
    int year,
  ) {
    final sum = account.items
        .where(
          (item) =>
              item.categoryId == categoryId &&
              item.periodStart.startsWith('$year-'),
        )
        .fold<double>(0, (acc, item) => acc + item.co2eTon);
    return store.roundTwo(sum);
  }

  bool _isValidYear(int year) {
    return year >= 2000 && year <= 2100;
  }

  String? _validatePeriod(String periodStart, String periodEnd) {
    final regex = RegExp(r'^(\d{4})-(0[1-9]|1[0-2])$');
    final startMatch = regex.firstMatch(periodStart.trim());
    final endMatch = regex.firstMatch(periodEnd.trim());
    if (startMatch == null || endMatch == null) {
      return 'Bulan selesai tidak boleh lebih awal dari bulan mulai dan harus di tahun yang sama.';
    }
    final startYear = int.parse(startMatch.group(1)!);
    final startMonth = int.parse(startMatch.group(2)!);
    final endYear = int.parse(endMatch.group(1)!);
    final endMonth = int.parse(endMatch.group(2)!);
    if (startYear != endYear || endMonth < startMonth) {
      return 'Bulan selesai tidak boleh lebih awal dari bulan mulai dan harus di tahun yang sama.';
    }
    return null;
  }
}
