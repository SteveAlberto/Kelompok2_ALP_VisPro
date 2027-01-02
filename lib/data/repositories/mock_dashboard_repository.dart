import 'package:c_metric/data/repositories/dashboard_repository.dart';
import 'package:c_metric/data/repositories/mock_data_store.dart';
import 'package:c_metric/domain/models/dashboard_data.dart';
import 'package:c_metric/domain/models/recommendation.dart';
import 'package:c_metric/domain/results/action_result.dart';
import 'package:c_metric/domain/rules/messages.dart';

class MockDashboardRepository implements DashboardRepository {
  final MockDataStore store;

  MockDashboardRepository({required this.store});

  @override
  Future<ActionResult<DashboardData>> getDashboard({required int year}) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final account = await store.resolveActiveAccount();
    if (account == null) {
      return ActionResult.failure(
        AppMessages.sessionExpired,
        isUnauthorized: true,
      );
    }
    if (year < 2000 || year > 2100) {
      return ActionResult.failure('Tahun laporan yang dipilih tidak valid.');
    }

    final yearItems = account.items
        .where((item) => item.periodStart.startsWith('$year-'))
        .toList();

    final scopeTotals = <int, double>{1: 0, 2: 0, 3: 0};
    final categoryTotals = <int, double>{};
    final monthlyScope1 = List<double>.filled(12, 0);
    final monthlyScope2 = List<double>.filled(12, 0);
    final monthlyScope3 = List<double>.filled(12, 0);

    for (final item in yearItems) {
      scopeTotals[item.scope] = (scopeTotals[item.scope] ?? 0) + item.co2eTon;
      categoryTotals[item.categoryId] =
          (categoryTotals[item.categoryId] ?? 0) + item.co2eTon;

      final startMonth = _extractMonth(item.periodStart, defaultMonth: 1);
      final endMonth = _extractMonth(item.periodEnd, defaultMonth: 12);
      final span = (endMonth - startMonth + 1).clamp(1, 12);
      final perMonth = item.co2eTon / span;

      for (var month = startMonth; month <= endMonth; month++) {
        final index = (month - 1).clamp(0, 11);
        final wave = _monthlyFactor(index);
        final amount = perMonth * wave;
        if (item.scope == 1) {
          monthlyScope1[index] += amount;
        } else if (item.scope == 2) {
          monthlyScope2[index] += amount;
        } else {
          monthlyScope3[index] += amount;
        }
      }
    }

    final totalCo2e = store.roundTwo(
      (scopeTotals[1] ?? 0) + (scopeTotals[2] ?? 0) + (scopeTotals[3] ?? 0),
    );

    final scopes = [1, 2, 3].map((scope) {
      final value = store.roundTwo(scopeTotals[scope] ?? 0);
      final share =
          totalCo2e > 0 ? store.roundTwo((value / totalCo2e) * 100) : 0.0;
      return ScopeEmission(
        scope: scope,
        co2eTon: value,
        sharePercent: share,
      );
    }).toList();

    final monthlyTrend = List<MonthlyTrendPoint>.generate(12, (index) {
      final s1 = store.roundTwo(monthlyScope1[index]);
      final s2 = store.roundTwo(monthlyScope2[index]);
      final s3 = store.roundTwo(monthlyScope3[index]);
      final monthText = (index + 1).toString().padLeft(2, '0');
      return MonthlyTrendPoint(
        month: '$year-$monthText',
        scope1: s1,
        scope2: s2,
        scope3: s3,
        total: store.roundTwo(s1 + s2 + s3),
      );
    });

    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topSources = sortedCategories.map((entry) {
      final category = store.findCategory(entry.key);
      final value = store.roundTwo(entry.value);
      final share =
          totalCo2e > 0 ? store.roundTwo((value / totalCo2e) * 100) : 0.0;
      return TopEmissionSource(
        categoryId: entry.key,
        name: category?.name ?? '',
        scope: category?.scope ?? 1,
        co2eTon: value,
        sharePercent: share,
      );
    }).toList();

    return ActionResult.success(
      DashboardData(
        year: year,
        totalCo2eTon: totalCo2e,
        changeVsPreviousYearPercent:
            totalCo2e > 0 ? account.changeVsPreviousYearPercent : null,
        scopes: scopes,
        monthlyTrend: monthlyTrend,
        topSources: topSources,
      ),
    );
  }

  @override
  Future<ActionResult<RecommendationListResponse>> getRecommendations({
    int? year,
    String scope = 'all',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    final account = await store.resolveActiveAccount();
    if (account == null) {
      return ActionResult.failure(
        AppMessages.sessionExpired,
        isUnauthorized: true,
      );
    }

    final targetYear = year ?? DateTime.now().year;
    if (targetYear < 2000 || targetYear > 2100) {
      return ActionResult.failure('Tahun laporan yang dipilih tidak valid.');
    }
    if (scope != 'all' && scope != '1' && scope != '2' && scope != '3') {
      return ActionResult.failure('Pilihan kelompok emisi tidak valid.');
    }

    final hasItems = account.items.any(
      (item) => item.periodStart.startsWith('$targetYear-'),
    );

    if (!hasItems) {
      return ActionResult.success(
        RecommendationListResponse(
          year: targetYear,
          totalCount: 0,
          recommendations: const [],
        ),
      );
    }

    final list = store.seedRecommendations.where((item) {
      if (scope == 'all') {
        return true;
      }
      final parsedScope = int.tryParse(scope);
      return parsedScope == item.scope;
    }).toList();

    list.sort(
      (a, b) => _priorityRank(a.priority).compareTo(_priorityRank(b.priority)),
    );

    return ActionResult.success(
      RecommendationListResponse(
        year: targetYear,
        totalCount: list.length,
        recommendations: list,
      ),
    );
  }

  int _extractMonth(String period, {required int defaultMonth}) {
    final parts = period.split('-');
    if (parts.length != 2) {
      return defaultMonth;
    }
    final parsed = int.tryParse(parts[1]);
    if (parsed == null || parsed < 1 || parsed > 12) {
      return defaultMonth;
    }
    return parsed;
  }

  double _monthlyFactor(int monthIndex) {
    const weights = [
      1.02,
      0.96,
      1.04,
      0.98,
      1.01,
      0.95,
      1.00,
      1.03,
      0.99,
      1.05,
      0.97,
      1.00,
    ];
    return weights[monthIndex.clamp(0, 11)];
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
}
