class RecommendationItem {
  final int recommendationId;
  final int scope;
  final String priority;
  final String status;
  final String title;
  final String description;
  final double? potentialReductionTon;

  const RecommendationItem({
    required this.recommendationId,
    required this.scope,
    required this.priority,
    required this.status,
    required this.title,
    required this.description,
    this.potentialReductionTon,
  });

  factory RecommendationItem.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['status'] as String?)?.trim();
    final status =
        rawStatus == null || rawStatus.isEmpty ? 'recommended' : rawStatus;
    final rawPriority = (json['priority'] as String?)?.trim();
    final priority =
        rawPriority == null || rawPriority.isEmpty ? 'medium' : rawPriority;

    return RecommendationItem(
      recommendationId: (json['recommendation_id'] as num?)?.toInt() ?? 0,
      scope: (json['scope'] as num?)?.toInt() ?? 1,
      priority: priority,
      status: status,
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      potentialReductionTon: _parseNullableDouble(
        json['potential_reduction_ton'],
      ),
    );
  }

  static double? _parseNullableDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value.trim());
    }
    return null;
  }

  RecommendationItem copyWith({
    int? recommendationId,
    int? scope,
    String? priority,
    String? status,
    String? title,
    String? description,
    double? potentialReductionTon,
  }) {
    return RecommendationItem(
      recommendationId: recommendationId ?? this.recommendationId,
      scope: scope ?? this.scope,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      title: title ?? this.title,
      description: description ?? this.description,
      potentialReductionTon:
          potentialReductionTon ?? this.potentialReductionTon,
    );
  }
}

class RecommendationListResponse {
  final int year;
  final int totalCount;
  final List<RecommendationItem> recommendations;

  const RecommendationListResponse({
    required this.year,
    required this.totalCount,
    required this.recommendations,
  });

  factory RecommendationListResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['recommendations'] as List<dynamic>?) ?? const [];
    final items = rawItems
        .whereType<Map<String, dynamic>>()
        .map(RecommendationItem.fromJson)
        .toList();

    return RecommendationListResponse(
      year: (json['year'] as num?)?.toInt() ?? DateTime.now().year,
      totalCount: (json['total_count'] as num?)?.toInt() ?? items.length,
      recommendations: items,
    );
  }
}
