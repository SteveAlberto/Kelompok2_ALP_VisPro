import 'package:c_metric/app/app_config.dart';
import 'package:c_metric/data/repositories/emission_repository.dart';
import 'package:c_metric/domain/models/category_summary.dart';
import 'package:c_metric/domain/models/emission_category.dart';
import 'package:c_metric/domain/models/emission_factor.dart';
import 'package:c_metric/domain/models/emission_item.dart';
import 'package:c_metric/domain/results/action_result.dart';
import 'package:flutter/foundation.dart';

class CalculatorViewModel extends ChangeNotifier {
  final EmissionRepository emissionRepository;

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
    required this.emissionRepository,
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
      final categoriesResult = await emissionRepository.getCategories();
      if (_isDisposed) {
        return;
      }
      if (categoriesResult.isSuccess && categoriesResult.data != null) {
        _categories = categoriesResult.data!;
      }
    }

    final summaryResult =
        await emissionRepository.getCategorySummary(year: _selectedYear);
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
  final EmissionRepository emissionRepository;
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
    required this.emissionRepository,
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

    final itemsResult = await emissionRepository.getItems(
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
      final factorsResult =
          await emissionRepository.getFactors(categoryId: categoryId);
      if (_isDisposed) {
        return;
      }
      if (factorsResult.isSuccess && factorsResult.data != null) {
        _factors = factorsResult.data!;
      }
    }

    final summaryResult =
        await emissionRepository.getCategorySummary(year: year);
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

    final result = await emissionRepository.setCategoryStatus(
      categoryId: categoryId,
      year: year,
      status: 'not_relevant',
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

    final result = await emissionRepository.setCategoryStatus(
      categoryId: categoryId,
      year: year,
      status: 'recorded',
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

    final result = await emissionRepository.deleteItem(itemId: itemId);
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