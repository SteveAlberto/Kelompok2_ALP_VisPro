import 'package:c_metric/app/app_config.dart';
import 'package:c_metric/data/repositories/emission_repository.dart';
import 'package:c_metric/domain/models/category_summary.dart';
import 'package:c_metric/domain/models/emission_category.dart';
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