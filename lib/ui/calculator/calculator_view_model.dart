import 'dart:async';

import 'package:c_metric/app/app_config.dart';
import 'package:c_metric/domain/models/category_summary.dart';
import 'package:c_metric/domain/models/emission_category.dart';
import 'package:c_metric/domain/models/emission_factor.dart';
import 'package:c_metric/domain/models/emission_item.dart';
import 'package:c_metric/domain/models/estimate_result.dart';
import 'package:c_metric/domain/results/action_result.dart';
import 'package:c_metric/domain/usecases/calculator/delete_item_usecase.dart';
import 'package:c_metric/domain/usecases/calculator/estimate_item_usecase.dart';
import 'package:c_metric/domain/usecases/calculator/load_categories_usecase.dart';
import 'package:c_metric/domain/usecases/calculator/load_factors_usecase.dart';
import 'package:c_metric/domain/usecases/calculator/save_item_usecase.dart';
import 'package:c_metric/domain/usecases/calculator/set_category_status_usecase.dart';
import 'package:flutter/foundation.dart';

class CalculatorViewModel extends ChangeNotifier {
  final LoadCategoriesUseCase loadCategoriesUseCase;

  int _selectedYear;
  int _selectedScope = 1;
  CategorySummaryResponse? _summary;
  List<EmissionCategory> _categories = const [];
  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _errorMessage;
  bool _isUnauthorized = false;
  bool _isDisposed = false;

  CalculatorViewModel({
    required this.loadCategoriesUseCase,
    int initialYear = AppConfig.defaultYear,
  }) : _selectedYear = initialYear;

  int get selectedYear => _selectedYear;
  int get selectedScope => _selectedScope;
  CategorySummaryResponse? get summary => _summary;
  List<EmissionCategory> get categories => _categories;
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;
  bool get isUnauthorized => _isUnauthorized;

  List<int> get availableYears => [
        AppConfig.defaultYear - 2,
        AppConfig.defaultYear - 1,
        AppConfig.defaultYear,
        AppConfig.defaultYear + 1,
      ];

  ScopeProgress get currentScopeProgress =>
      _summary?.progressForScope(_selectedScope) ??
      const ScopeProgress(done: 0, total: 5);

  List<CategorySummaryItem> get currentScopeCategories {
    final list = _summary?.categoriesForScope(_selectedScope) ?? const [];
    final sorted = List<CategorySummaryItem>.from(list);
    sorted.sort((a, b) => a.categoryId.compareTo(b.categoryId));
    return sorted;
  }

  double get currentScopeTotalCo2e {
    return currentScopeCategories.fold<double>(
      0,
      (sum, item) => sum + item.co2eTon,
    );
  }

  double get yearTotalCo2e {
    final all = _summary?.categories ?? const <CategorySummaryItem>[];
    return all.fold<double>(0, (sum, item) => sum + item.co2eTon);
  }

  int get totalDoneCategories {
    final s = _summary;
    if (s == null) {
      return 0;
    }
    return s.scope1.done + s.scope2.done + s.scope3.done;
  }

  ScopeProgress progressForScope(int scope) {
    return _summary?.progressForScope(scope) ??
        const ScopeProgress(done: 0, total: 5);
  }

  bool supportsEstimateFor(int categoryId) {
    for (final category in _categories) {
      if (category.categoryId == categoryId) {
        return category.supportsEstimate;
      }
    }
    return EmissionCategory.estimateSupportedIds.contains(categoryId);
  }

  CategorySummaryItem? findSummaryItem(int categoryId) {
    final list = _summary?.categories ?? const <CategorySummaryItem>[];
    for (final item in list) {
      if (item.categoryId == categoryId) {
        return item;
      }
    }
    return null;
  }

  void setScope(int scope) {
    if (scope < 1 || scope > 3 || _selectedScope == scope) {
      return;
    }
    _selectedScope = scope;
    _safeNotify();
  }

  Future<void> setYear(int year) async {
    if (_selectedYear == year) {
      return;
    }
    _selectedYear = year;
    await loadSummary(showLoading: true);
  }

  Future<void> loadSummary({bool showLoading = true}) async {
    if (showLoading) {
      _isLoading = true;
    } else {
      _isRefreshing = true;
    }
    _errorMessage = null;
    _isUnauthorized = false;
    _safeNotify();

    if (_categories.isEmpty) {
      final categoriesResult = await loadCategoriesUseCase.getCategories();
      if (_isDisposed) {
        return;
      }
      if (categoriesResult.isSuccess && categoriesResult.data != null) {
        _categories = categoriesResult.data!;
      }
    }

    final summaryResult = await loadCategoriesUseCase(year: _selectedYear);
    if (_isDisposed) {
      return;
    }

    _isLoading = false;
    _isRefreshing = false;

    if (summaryResult.isUnauthorized) {
      _isUnauthorized = true;
      _safeNotify();
      return;
    }

    if (summaryResult.isFailure) {
      _errorMessage = summaryResult.message;
    } else {
      _summary = summaryResult.data;
    }
    _safeNotify();
  }

  void clearError() {
    _errorMessage = null;
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

class CategoryDetailViewModel extends ChangeNotifier {
  final LoadCategoriesUseCase loadCategoriesUseCase;
  final LoadFactorsUseCase loadFactorsUseCase;
  final DeleteItemUseCase deleteItemUseCase;
  final SetCategoryStatusUseCase setCategoryStatusUseCase;
  final int categoryId;
  final int scope;
  final String categoryName;
  final int year;
  final bool supportsEstimate;

  String _status;
  double _totalCo2eTon;
  List<EmissionItem> _items = const [];
  List<EmissionFactor> _factors = const [];
  bool _isLoading = true;
  bool _isSavingStatus = false;
  int? _deletingItemId;
  bool _hasChanges = false;
  bool _isUnauthorized = false;
  String? _errorMessage;
  bool _isDisposed = false;

  CategoryDetailViewModel({
    required this.loadCategoriesUseCase,
    required this.loadFactorsUseCase,
    required this.deleteItemUseCase,
    required this.setCategoryStatusUseCase,
    required this.categoryId,
    required this.scope,
    required this.categoryName,
    required this.year,
    required this.supportsEstimate,
    required String initialStatus,
    required double initialCo2eTon,
  })  : _status = initialStatus,
        _totalCo2eTon = initialCo2eTon;

  String get status => _status;
  double get totalCo2eTon => _totalCo2eTon;
  List<EmissionItem> get items => _items;
  List<EmissionFactor> get factors => _factors;
  bool get isLoading => _isLoading;
  bool get isSavingStatus => _isSavingStatus;
  int? get deletingItemId => _deletingItemId;
  bool get hasChanges => _hasChanges;
  bool get isUnauthorized => _isUnauthorized;
  String? get errorMessage => _errorMessage;
  bool get isNotRelevant => _status == 'not_relevant';
  bool get canSaveRecorded => _items.isNotEmpty && !_isSavingStatus;

  Future<void> loadDetail({bool showLoading = true}) async {
    if (showLoading) {
      _isLoading = true;
      _safeNotify();
    }
    _errorMessage = null;
    _isUnauthorized = false;

    final itemsResult = await loadCategoriesUseCase.getItems(
      year: year,
      categoryId: categoryId,
    );
    if (_isDisposed) {
      return;
    }

    if (itemsResult.isUnauthorized) {
      _isUnauthorized = true;
      _isLoading = false;
      _safeNotify();
      return;
    }

    if (itemsResult.isSuccess && itemsResult.data != null) {
      _items = List<EmissionItem>.from(itemsResult.data!.items);
      _totalCo2eTon = itemsResult.data!.totalCo2eTon;
    } else if (itemsResult.isFailure) {
      _errorMessage = itemsResult.message;
    }

    if (_factors.isEmpty) {
      final factorsResult = await loadFactorsUseCase(categoryId: categoryId);
      if (_isDisposed) {
        return;
      }
      if (factorsResult.isSuccess && factorsResult.data != null) {
        _factors = factorsResult.data!;
      }
    }

    final summaryResult = await loadCategoriesUseCase(year: year);
    if (_isDisposed) {
      return;
    }
    if (summaryResult.isUnauthorized) {
      _isUnauthorized = true;
      _isLoading = false;
      _safeNotify();
      return;
    }
    if (summaryResult.isSuccess && summaryResult.data != null) {
      for (final entry in summaryResult.data!.categories) {
        if (entry.categoryId == categoryId) {
          _status = entry.status;
          _totalCo2eTon = entry.co2eTon;
          break;
        }
      }
    }

    _isLoading = false;
    _safeNotify();
  }

  Future<ActionResult<String>> toggleNotRelevant(bool nextValue) async {
    if (!nextValue) {
      return ActionResult.failure(
        'Tambahkan data baru di kategori ini jika perusahaan mulai memakainya.',
      );
    }

    if (_items.isNotEmpty) {
      return ActionResult.failure(
        'Hapus semua data di kategori ini dulu sebelum menandainya tidak dipakai.',
      );
    }

    _isSavingStatus = true;
    _safeNotify();

    final result = await setCategoryStatusUseCase(
      categoryId: categoryId,
      year: year,
      status: 'not_relevant',
      currentItemsCount: _items.length,
    );
    if (_isDisposed) {
      return result;
    }

    _isSavingStatus = false;
    if (result.isUnauthorized) {
      _isUnauthorized = true;
      _safeNotify();
      return result;
    }

    if (result.isSuccess) {
      _status = 'not_relevant';
      _hasChanges = true;
    }
    _safeNotify();
    return result;
  }

  Future<ActionResult<String>> saveAsRecorded() async {
    if (_items.isEmpty) {
      return ActionResult.failure(
        'Tambahkan minimal 1 data dulu sebelum menyimpan kategori.',
      );
    }

    _isSavingStatus = true;
    _safeNotify();

    final result = await setCategoryStatusUseCase(
      categoryId: categoryId,
      year: year,
      status: 'recorded',
      currentItemsCount: _items.length,
    );
    if (_isDisposed) {
      return result;
    }

    _isSavingStatus = false;
    if (result.isUnauthorized) {
      _isUnauthorized = true;
      _safeNotify();
      return result;
    }

    if (result.isSuccess) {
      _status = 'recorded';
      _hasChanges = true;
    }
    _safeNotify();
    return result;
  }

  Future<ActionResult<ItemMutationResult>> deleteItem(int itemId) async {
    _deletingItemId = itemId;
    _safeNotify();

    final result = await deleteItemUseCase(itemId: itemId);
    if (_isDisposed) {
      return result;
    }

    _deletingItemId = null;
    if (result.isUnauthorized) {
      _isUnauthorized = true;
      _safeNotify();
      return result;
    }

    if (result.isSuccess && result.data != null) {
      _items = _items.where((item) => item.itemId != itemId).toList();
      _status = result.data!.categoryStatus;
      _totalCo2eTon = result.data!.categoryCo2eTon;
      _hasChanges = true;
    }
    _safeNotify();
    return result;
  }

  void applyMutation(ItemMutationResult result, {required bool isEdit}) {
    final mutatedItem = result.item;
    if (mutatedItem != null) {
      if (isEdit) {
        _items = _items
            .map(
              (item) => item.itemId == mutatedItem.itemId ? mutatedItem : item,
            )
            .toList();
      } else {
        _items = [..._items, mutatedItem];
      }
    }
    _status = result.categoryStatus;
    _totalCo2eTon = result.categoryCo2eTon;
    _hasChanges = true;
    _safeNotify();
  }

  void clearError() {
    _errorMessage = null;
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

class ItemFormViewModel extends ChangeNotifier {
  final LoadFactorsUseCase loadFactorsUseCase;
  final EstimateItemUseCase estimateItemUseCase;
  final SaveItemUseCase saveItemUseCase;
  final int categoryId;
  final bool supportsEstimate;

  List<EmissionFactor> _factors = const [];
  bool _isLoadingFactors = true;
  bool _isEstimating = false;
  bool _isSubmitting = false;
  EstimateResult? _estimateResult;
  String? _estimateHint;
  String? _estimateError;
  String? _factorsError;
  Timer? _debounceTimer;
  int _estimateSeq = 0;
  bool _isDisposed = false;

  ItemFormViewModel({
    required this.loadFactorsUseCase,
    required this.estimateItemUseCase,
    required this.saveItemUseCase,
    required this.categoryId,
    required this.supportsEstimate,
    List<EmissionFactor> initialFactors = const [],
  }) : _factors = initialFactors,
       _isLoadingFactors = initialFactors.isEmpty;

  List<EmissionFactor> get factors => _factors;
  bool get isLoadingFactors => _isLoadingFactors;
  bool get isEstimating => _isEstimating;
  bool get isSubmitting => _isSubmitting;
  EstimateResult? get estimateResult => _estimateResult;
  String? get estimateHint => _estimateHint;
  String? get estimateError => _estimateError;
  String? get factorsError => _factorsError;

  EmissionFactor? findFactor(int? factorId) {
    if (factorId == null) {
      return null;
    }
    for (final factor in _factors) {
      if (factor.factorId == factorId) {
        return factor;
      }
    }
    return null;
  }

  Future<void> loadFactors() async {
    if (_factors.isNotEmpty) {
      _isLoadingFactors = false;
      _safeNotify();
      return;
    }

    _isLoadingFactors = true;
    _factorsError = null;
    _safeNotify();

    final result = await loadFactorsUseCase(categoryId: categoryId);
    if (_isDisposed) {
      return;
    }

    _isLoadingFactors = false;
    if (result.isSuccess && result.data != null) {
      _factors = result.data!;
    } else {
      _factorsError = result.message;
    }
    _safeNotify();
  }

  void scheduleEstimate({
    required String calculationMethod,
    required int? factorId,
    required double? quantity,
    required Map<String, dynamic> details,
    bool immediate = false,
  }) {
    _debounceTimer?.cancel();
    _estimateSeq += 1;
    final requestSeq = _estimateSeq;

    if (factorId == null) {
      _isEstimating = false;
      _estimateResult = null;
      _estimateError = null;
      _estimateHint = 'Pilih sumber emisi terlebih dulu untuk menghitung.';
      _safeNotify();
      return;
    }

    if (calculationMethod == 'actual') {
      if (quantity == null || quantity <= 0) {
        _isEstimating = false;
        _estimateResult = null;
        _estimateError = null;
        _estimateHint =
            'Masukkan jumlah aktivitas untuk melihat perkiraan emisi.';
        _safeNotify();
        return;
      }
    } else {
      final ready = _isEstimateDetailsReady(details);
      if (!ready) {
        _isEstimating = false;
        _estimateResult = null;
        _estimateError = null;
        _estimateHint =
            'Lengkapi rincian perkiraan untuk menghitung emisi otomatis.';
        _safeNotify();
        return;
      }
    }

    _isEstimating = true;
    _estimateError = null;
    _estimateHint = null;
    _safeNotify();

    if (immediate) {
      _runEstimate(
        requestSeq: requestSeq,
        calculationMethod: calculationMethod,
        factorId: factorId,
        quantity: quantity ?? 0,
        details: Map<String, dynamic>.from(details),
      );
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _runEstimate(
        requestSeq: requestSeq,
        calculationMethod: calculationMethod,
        factorId: factorId,
        quantity: quantity ?? 0,
        details: Map<String, dynamic>.from(details),
      );
    });
  }

  Future<void> _runEstimate({
    required int requestSeq,
    required String calculationMethod,
    required int factorId,
    required double quantity,
    required Map<String, dynamic> details,
  }) async {
    final result = await estimateItemUseCase(
      categoryId: categoryId,
      calculationMethod: calculationMethod,
      factorId: factorId,
      quantity: quantity,
      details: details,
    );

    if (_isDisposed || requestSeq != _estimateSeq) {
      return;
    }

    _isEstimating = false;
    if (result.isSuccess && result.data != null) {
      _estimateResult = result.data;
      _estimateError = null;
      _estimateHint = null;
    } else {
      _estimateResult = null;
      _estimateError = result.message;
    }
    _safeNotify();
  }

  bool _isEstimateDetailsReady(Map<String, dynamic> details) {
    if (categoryId == 1) {
      final distance = (details['distance_km'] as num?)?.toDouble();
      return distance != null && distance > 0;
    }
    if (categoryId == 11) {
      final spend = (details['spend_idr'] as num?)?.toDouble();
      return spend != null && spend > 0;
    }
    if (categoryId == 12) {
      final loadTon = (details['load_ton'] as num?)?.toDouble();
      final distance = (details['distance_km'] as num?)?.toDouble();
      return loadTon != null &&
          loadTon > 0 &&
          distance != null &&
          distance > 0;
    }
    return false;
  }

  Future<ActionResult<ItemMutationResult>> submit({
    int? existingItemId,
    required String name,
    required String calculationMethod,
    required int factorId,
    required double quantity,
    required String periodStart,
    required String periodEnd,
    String? dataSource,
    required Map<String, dynamic> details,
  }) async {
    _isSubmitting = true;
    _safeNotify();

    final result = await saveItemUseCase(
      itemId: existingItemId,
      categoryId: categoryId,
      name: name,
      calculationMethod: calculationMethod,
      factorId: factorId,
      quantity: quantity,
      periodStart: periodStart,
      periodEnd: periodEnd,
      dataSource: dataSource,
      details: details,
    );

    if (_isDisposed) {
      return result;
    }

    _isSubmitting = false;
    _safeNotify();
    return result;
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _isDisposed = true;
    super.dispose();
  }
}
