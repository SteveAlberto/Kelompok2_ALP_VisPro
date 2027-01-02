import 'dart:convert';

import 'package:c_metric/app/app_config.dart';
import 'package:c_metric/domain/models/recommendation.dart';
import 'package:c_metric/domain/usecases/dashboard/load_recommendations_usecase.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecommendationsViewModel extends ChangeNotifier {
  static const String _localStatusPrefix = 'cmetric_local_rec_status_';

  final LoadRecommendationsUseCase loadRecommendationsUseCase;

  int _selectedYear;
  String _selectedScope = 'all';
  List<RecommendationItem> _allItems = const [];
  List<RecommendationItem> _items = const [];
  Map<int, String> _localStatuses = {};
  bool _isLoading = true;
  bool _isUnauthorized = false;
  String? _errorMessage;
  bool _isDisposed = false;

  RecommendationsViewModel({
    required this.loadRecommendationsUseCase,
    int initialYear = AppConfig.defaultYear,
  }) : _selectedYear = initialYear;

  int get selectedYear => _selectedYear;
  String get selectedScope => _selectedScope;
  List<RecommendationItem> get items => _items;
  int get totalAllCount => _allItems.length;
  bool get isLoading => _isLoading;
  bool get isUnauthorized => _isUnauthorized;
  String? get errorMessage => _errorMessage;

  List<int> get availableYears => [
        AppConfig.defaultYear - 2,
        AppConfig.defaultYear - 1,
        AppConfig.defaultYear,
        AppConfig.defaultYear + 1,
      ];

  double get totalPotentialReductionTon {
    return _items.fold<double>(
      0,
      (sum, item) => sum + (item.potentialReductionTon ?? 0).abs(),
    );
  }

  bool get hasAnyPotentialReduction =>
      _items.any((item) => item.potentialReductionTon != null);

  int get savedPlanCount {
    return _allItems
        .where(
          (item) =>
              item.status == 'evaluating' || item.status == 'in_progress',
        )
        .length;
  }

  bool isSavedLocally(int recommendationId) {
    return _localStatuses.containsKey(recommendationId);
  }

  Future<void> setYear(int year) async {
    if (_selectedYear == year) {
      return;
    }
    _selectedYear = year;
    await loadRecommendations(showLoading: true);
  }

  Future<void> setScope(String scope) async {
    if (_selectedScope == scope) {
      return;
    }
    _selectedScope = scope;
    if (scope == 'saved') {
      _applyVisibleFilter();
      _safeNotify();
      return;
    }
    await loadRecommendations(showLoading: true);
  }

  Future<void> loadRecommendations({bool showLoading = true}) async {
    if (showLoading) {
      _isLoading = true;
    }
    _errorMessage = null;
    _isUnauthorized = false;
    _safeNotify();

    await _loadLocalStatuses(_selectedYear);
    if (_isDisposed) {
      return;
    }

    final apiScope =
        _selectedScope == 'saved' ? 'all' : _selectedScope;

    final allResult = await loadRecommendationsUseCase(
      year: _selectedYear,
      scope: 'all',
    );
    if (_isDisposed) {
      return;
    }

    if (allResult.isUnauthorized) {
      _isLoading = false;
      _isUnauthorized = true;
      _safeNotify();
      return;
    }

    if (allResult.isSuccess && allResult.data != null) {
      _allItems = _mapAndSort(allResult.data!.recommendations);
    }

    if (apiScope == 'all') {
      _isLoading = false;
      if (allResult.isFailure || allResult.data == null) {
        _errorMessage = allResult.message;
        _allItems = const [];
        _items = const [];
      } else {
        _applyVisibleFilter();
      }
      _safeNotify();
      return;
    }

    final scopedResult = await loadRecommendationsUseCase(
      year: _selectedYear,
      scope: apiScope,
    );
    if (_isDisposed) {
      return;
    }

    _isLoading = false;
    if (scopedResult.isUnauthorized) {
      _isUnauthorized = true;
      _safeNotify();
      return;
    }

    if (scopedResult.isFailure || scopedResult.data == null) {
      _errorMessage = scopedResult.message;
      _items = const [];
      _safeNotify();
      return;
    }

    _items = _mapAndSort(scopedResult.data!.recommendations);
    _safeNotify();
  }

  List<RecommendationItem> _mapAndSort(List<RecommendationItem> source) {
    final mapped = source.map((item) {
      final normalizedStatus = _normalizeStatus(item.status);
      final localStatus = _localStatuses[item.recommendationId];
      return item.copyWith(status: localStatus ?? normalizedStatus);
    }).toList();

    mapped.sort(
      (a, b) => _priorityRank(a.priority).compareTo(_priorityRank(b.priority)),
    );
    return mapped;
  }

  void _applyVisibleFilter() {
    if (_selectedScope == 'saved') {
      _items = _allItems
          .where(
            (item) =>
                item.status == 'in_progress' || item.status == 'evaluating',
          )
          .toList();
      return;
    }
    if (_selectedScope == 'all') {
      _items = List<RecommendationItem>.from(_allItems);
      return;
    }
    final parsedScope = int.tryParse(_selectedScope);
    _items = _allItems.where((item) => item.scope == parsedScope).toList();
  }

  Future<void> updateLocalStatus(
    int recommendationId,
    String newStatus,
  ) async {
    final normalized = _normalizeStatus(newStatus);
    _localStatuses[recommendationId] = normalized;
    _allItems = _allItems
        .map(
          (item) => item.recommendationId == recommendationId
              ? item.copyWith(status: normalized)
              : item,
        )
        .toList();
    _items = _items
        .map(
          (item) => item.recommendationId == recommendationId
              ? item.copyWith(status: normalized)
              : item,
        )
        .toList();
    if (_selectedScope == 'saved') {
      _applyVisibleFilter();
    }
    _safeNotify();
    await _saveLocalStatuses(_selectedYear);
  }

  Future<void> _loadLocalStatuses(int year) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_localStatusPrefix$year');
      if (raw == null || raw.isEmpty) {
        _localStatuses = {};
        return;
      }
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        final next = <int, String>{};
        decoded.forEach((key, value) {
          final id = int.tryParse(key.toString());
          if (id != null && value is String) {
            next[id] = _normalizeStatus(value);
          }
        });
        _localStatuses = next;
      } else {
        _localStatuses = {};
      }
    } catch (_) {
      _localStatuses = {};
    }
  }

  Future<void> _saveLocalStatuses(int year) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encodedMap = <String, String>{};
      _localStatuses.forEach((key, value) {
        encodedMap[key.toString()] = value;
      });
      await prefs.setString(
        '$_localStatusPrefix$year',
        jsonEncode(encodedMap),
      );
    } catch (_) {}
  }

  String _normalizeStatus(String raw) {
    switch (raw) {
      case 'evaluating':
      case 'in_progress':
      case 'recommended':
        return raw;
      default:
        return 'recommended';
    }
  }

  int _priorityRank(String priority) {
    switch (priority) {
      case 'high':
        return 0;
      case 'medium':
        return 1;
      case 'low':
        return 2;
      default:
        return 3;
    }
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
