import 'dart:convert';

import 'package:c_metric/app/app_config.dart';
import 'package:c_metric/data/repositories/dashboard_repository.dart';
import 'package:c_metric/domain/models/recommendation.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecommendationsViewModel extends ChangeNotifier {
  static const String _localStatusPrefix = 'cmetric_local_rec_status_';

  final DashboardRepository dashboardRepository;

  int _selectedYear;
  String _selectedScope = 'all';
  List<RecommendationItem> _items = const [];
  Map<int, String> _localStatuses = {};
  bool _isLoading = true;
  bool _isUnauthorized = false;
  String? _errorMessage;
  bool _isDisposed = false;

  RecommendationsViewModel({
    required this.dashboardRepository,
    int initialYear = AppConfig.defaultYear,
  }) : _selectedYear = initialYear;

  int get selectedYear => _selectedYear;
  String get selectedScope => _selectedScope;
  List<RecommendationItem> get items => _items;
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

  int get activePlanCount {
    return _items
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

    final result = await dashboardRepository.getRecommendations(
      year: _selectedYear,
      scope: _selectedScope,
    );
    if (_isDisposed) {
      return;
    }

    _isLoading = false;
    if (result.isUnauthorized) {
      _isUnauthorized = true;
      _safeNotify();
      return;
    }

    if (result.isFailure || result.data == null) {
      _errorMessage = result.message;
      _items = const [];
      _safeNotify();
      return;
    }

    final mapped = result.data!.recommendations.map((item) {
      final normalizedStatus = _normalizeStatus(item.status);
      final localStatus = _localStatuses[item.recommendationId];
      return item.copyWith(status: localStatus ?? normalizedStatus);
    }).toList();

    mapped.sort(
      (a, b) => _priorityRank(a.priority).compareTo(_priorityRank(b.priority)),
    );

    _items = mapped;
    _safeNotify();
  }

  Future<void> updateLocalStatus(
    int recommendationId,
    String newStatus,
  ) async {
    final normalized = _normalizeStatus(newStatus);
    _localStatuses[recommendationId] = normalized;
    _items = _items
        .map(
          (item) => item.recommendationId == recommendationId
              ? item.copyWith(status: normalized)
              : item,
        )
        .toList();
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