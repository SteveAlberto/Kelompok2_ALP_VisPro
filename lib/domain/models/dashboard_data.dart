class ScopeEmission {
  final int scope;
  final double co2eTon;
  final double sharePercent;

  const ScopeEmission({
    required this.scope,
    required this.co2eTon,
    required this.sharePercent,
  });

  factory ScopeEmission.fromJson(Map<String, dynamic> json) {
    return ScopeEmission(
      scope: (json['scope'] as num?)?.toInt() ?? 1,
      co2eTon: (json['co2e_ton'] as num?)?.toDouble() ?? 0,
      sharePercent: (json['share_percent'] as num?)?.toDouble() ?? 0,
    );
  }
}

class MonthlyTrendPoint {
  final String month;
  final double scope1;
  final double scope2;
  final double scope3;
  final double total;

  const MonthlyTrendPoint({
    required this.month,
    required this.scope1,
    required this.scope2,
    required this.scope3,
    required this.total,
  });

  factory MonthlyTrendPoint.fromJson(Map<String, dynamic> json) {
    return MonthlyTrendPoint(
      month: (json['month'] as String?) ?? '',
      scope1: (json['scope1'] as num?)?.toDouble() ?? 0,
      scope2: (json['scope2'] as num?)?.toDouble() ?? 0,
      scope3: (json['scope3'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num?)?.toDouble() ?? 0,
    );
  }
}

class TopEmissionSource {
  final int categoryId;
  final String name;
  final int scope;
  final double co2eTon;
  final double sharePercent;

  const TopEmissionSource({
    required this.categoryId,
    required this.name,
    required this.scope,
    required this.co2eTon,
    required this.sharePercent,
  });

  factory TopEmissionSource.fromJson(Map<String, dynamic> json) {
    return TopEmissionSource(
      categoryId: (json['category_id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      scope: (json['scope'] as num?)?.toInt() ?? 1,
      co2eTon: (json['co2e_ton'] as num?)?.toDouble() ?? 0,
      sharePercent: (json['share_percent'] as num?)?.toDouble() ?? 0,
    );
  }
}

class DashboardData {
  final int year;
  final double totalCo2eTon;
  final double? changeVsPreviousYearPercent;
  final List<ScopeEmission> scopes;
  final List<MonthlyTrendPoint> monthlyTrend;
  final List<TopEmissionSource> topSources;

  const DashboardData({
    required this.year,
    required this.totalCo2eTon,
    this.changeVsPreviousYearPercent,
    required this.scopes,
    required this.monthlyTrend,
    required this.topSources,
  });

  ScopeEmission scopeByNumber(int scope) {
    for (final item in scopes) {
      if (item.scope == scope) {
        return item;
      }
    }
    return ScopeEmission(scope: scope, co2eTon: 0, sharePercent: 0);
  }

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final rawScopes = (json['scopes'] as List<dynamic>?) ?? const [];
    final rawTrend = (json['monthly_trend'] as List<dynamic>?) ?? const [];
    final rawSources = (json['top_sources'] as List<dynamic>?) ?? const [];

    return DashboardData(
      year: (json['year'] as num?)?.toInt() ?? DateTime.now().year,
      totalCo2eTon: (json['total_co2e_ton'] as num?)?.toDouble() ?? 0,
      changeVsPreviousYearPercent:
          (json['change_vs_previous_year_percent'] as num?)?.toDouble(),
      scopes: rawScopes
          .whereType<Map<String, dynamic>>()
          .map(ScopeEmission.fromJson)
          .toList(),
      monthlyTrend: rawTrend
          .whereType<Map<String, dynamic>>()
          .map(MonthlyTrendPoint.fromJson)
          .toList(),
      topSources: rawSources
          .whereType<Map<String, dynamic>>()
          .map(TopEmissionSource.fromJson)
          .toList(),
    );
  }
}
