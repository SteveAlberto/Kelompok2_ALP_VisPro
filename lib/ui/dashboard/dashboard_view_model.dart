import 'package:c_metric/app/app.dart';
import 'package:c_metric/app/app_config.dart';
import 'package:c_metric/domain/models/category_summary.dart';
import 'package:c_metric/domain/models/dashboard_data.dart';
import 'package:c_metric/domain/usecases/calculator/load_categories_usecase.dart';
import 'package:c_metric/domain/usecases/dashboard/load_dashboard_usecase.dart';
import 'package:flutter/foundation.dart';

class DashboardViewModel extends ChangeNotifier {
  static const List<int> availableYears = [
    AppConfig.defaultYear - 2,
    AppConfig.defaultYear - 1,
    AppConfig.defaultYear,
    AppConfig.defaultYear + 1,
  ];

  final LoadDashboardUseCase loadDashboardUseCase;
  final LoadCategoriesUseCase loadCategoriesUseCase;
  final SessionController sessionController;

  int _selectedYear = AppConfig.defaultYear;
  int? _selectedMonthIndex;
  DashboardData? _dashboard;
  CategorySummaryResponse? _summary;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDisposed = false;

  DashboardViewModel({
    required this.loadDashboardUseCase,
    required this.loadCategoriesUseCase,
    required this.sessionController,
  });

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

  int get selectedYear => _selectedYear;
  int? get selectedMonthIndex => _selectedMonthIndex;
  DashboardData? get dashboard => _dashboard;
  CategorySummaryResponse? get summary => _summary;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get hasData =>
      (_dashboard?.totalCo2eTon ?? 0) > 0 ||
      (_summary?.historyCategories.isNotEmpty ?? false);

  List<CategorySummaryItem> get historyItems =>
      _summary?.historyCategories ?? const [];

  int get completedCategoriesCount {
    final current = _summary;
    if (current == null) {
      return 0;
    }
    return current.scope1.done + current.scope2.done + current.scope3.done;
  }

  int get totalCategoriesCount {
    final current = _summary;
    if (current == null) {
      return 15;
    }
    return current.scope1.total + current.scope2.total + current.scope3.total;
  }

  List<MonthlyTrendPoint> get monthlyTrend {
    final raw = _dashboard?.monthlyTrend ?? const [];
    final byMonth = <int, MonthlyTrendPoint>{};
    for (final point in raw) {
      final parts = point.month.split('-');
      if (parts.length == 2) {
        final month = int.tryParse(parts[1]);
        if (month != null && month >= 1 && month <= 12) {
          byMonth[month] = point;
        }
      }
    }
    return List<MonthlyTrendPoint>.generate(12, (index) {
      final monthNumber = index + 1;
      final existing = byMonth[monthNumber];
      if (existing != null) {
        return existing;
      }
      final monthText = monthNumber.toString().padLeft(2, '0');
      return MonthlyTrendPoint(
        month: '$_selectedYear-$monthText',
        scope1: 0,
        scope2: 0,
        scope3: 0,
        total: 0,
      );
    });
  }

  MonthlyTrendPoint? get selectedMonthPoint {
    final index = _selectedMonthIndex;
    if (index == null || index < 0 || index > 11) {
      return null;
    }
    return monthlyTrend[index];
  }

  double? get selectedMonthChangePercent {
    final index = _selectedMonthIndex;
    if (index == null || index <= 0 || index > 11) {
      return null;
    }
    final list = monthlyTrend;
    final previous = list[index - 1].total;
    final current = list[index].total;
    if (previous <= 0) {
      return null;
    }
    return ((current - previous) / previous) * 100;
  }

  void selectMonth(int? monthIndex) {
    if (monthIndex == _selectedMonthIndex) {
      _selectedMonthIndex = null;
    } else {
      _selectedMonthIndex = monthIndex;
    }
    _safeNotify();
  }

  Future<void> loadDashboard({bool showLoader = true}) async {
    if (showLoader) {
      _isLoading = true;
      _errorMessage = null;
      _safeNotify();
    } else {
      _errorMessage = null;
    }

    final dashboardFuture = loadDashboardUseCase(year: _selectedYear);
    final summaryFuture = loadCategoriesUseCase(year: _selectedYear);
    final dashboardResult = await dashboardFuture;
    final summaryResult = await summaryFuture;
    if (_isDisposed) {
      return;
    }

    if (dashboardResult.isUnauthorized || summaryResult.isUnauthorized) {
      _isLoading = false;
      _safeNotify();
      await sessionController.handleUnauthorized();
      return;
    }

    if (dashboardResult.isFailure) {
      _errorMessage = dashboardResult.message;
    } else if (summaryResult.isFailure) {
      _errorMessage = summaryResult.message;
    }

    if (dashboardResult.isSuccess) {
      _dashboard = dashboardResult.data;
    }
    if (summaryResult.isSuccess) {
      _summary = summaryResult.data;
    }

    _isLoading = false;
    _safeNotify();
  }

  Future<void> selectYear(int year) async {
    if (year == _selectedYear) {
      return;
    }
    _selectedYear = year;
    _selectedMonthIndex = null;
    await loadDashboard();
  }
}
