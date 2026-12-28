class ScopeProgress {
  final int done;
  final int total;

  const ScopeProgress({
    required this.done,
    required this.total,
  });

  factory ScopeProgress.fromJson(Map<String, dynamic> json) {
    return ScopeProgress(
      done: (json['done'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 5,
    );
  }
}

class CategorySummaryItem {
  final int categoryId;
  final int scope;
  final String name;
  final String status;
  final int itemsCount;
  final double co2eTon;

  const CategorySummaryItem({
    required this.categoryId,
    required this.scope,
    required this.name,
    required this.status,
    required this.itemsCount,
    required this.co2eTon,
  });

  factory CategorySummaryItem.fromJson(Map<String, dynamic> json) {
    return CategorySummaryItem(
      categoryId: (json['category_id'] as num?)?.toInt() ?? 0,
      scope: (json['scope'] as num?)?.toInt() ?? 1,
      name: (json['name'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'not_started',
      itemsCount: (json['items_count'] as num?)?.toInt() ?? 0,
      co2eTon: (json['co2e_ton'] as num?)?.toDouble() ?? 0,
    );
  }

  CategorySummaryItem copyWith({
    int? categoryId,
    int? scope,
    String? name,
    String? status,
    int? itemsCount,
    double? co2eTon,
  }) {
    return CategorySummaryItem(
      categoryId: categoryId ?? this.categoryId,
      scope: scope ?? this.scope,
      name: name ?? this.name,
      status: status ?? this.status,
      itemsCount: itemsCount ?? this.itemsCount,
      co2eTon: co2eTon ?? this.co2eTon,
    );
  }
}

class CategorySummaryResponse {
  final int year;
  final ScopeProgress scope1;
  final ScopeProgress scope2;
  final ScopeProgress scope3;
  final List<CategorySummaryItem> categories;

  const CategorySummaryResponse({
    required this.year,
    required this.scope1,
    required this.scope2,
    required this.scope3,
    required this.categories,
  });

  ScopeProgress progressForScope(int scope) {
    switch (scope) {
      case 1:
        return scope1;
      case 2:
        return scope2;
      case 3:
        return scope3;
      default:
        return const ScopeProgress(done: 0, total: 5);
    }
  }

  List<CategorySummaryItem> categoriesForScope(int scope) {
    return categories.where((item) => item.scope == scope).toList();
  }

  List<CategorySummaryItem> get historyCategories {
    return categories
        .where((item) => item.status == 'recorded' || item.status == 'draft')
        .toList();
  }

  factory CategorySummaryResponse.fromJson(Map<String, dynamic> json) {
    final progressMap =
        (json['progress'] as Map<String, dynamic>?) ?? const {};
    final rawCategories = (json['categories'] as List<dynamic>?) ?? const [];

    return CategorySummaryResponse(
      year: (json['year'] as num?)?.toInt() ?? DateTime.now().year,
      scope1: ScopeProgress.fromJson(
        (progressMap['scope1'] as Map<String, dynamic>?) ?? const {},
      ),
      scope2: ScopeProgress.fromJson(
        (progressMap['scope2'] as Map<String, dynamic>?) ?? const {},
      ),
      scope3: ScopeProgress.fromJson(
        (progressMap['scope3'] as Map<String, dynamic>?) ?? const {},
      ),
      categories: rawCategories
          .whereType<Map<String, dynamic>>()
          .map(CategorySummaryItem.fromJson)
          .toList(),
    );
  }
}
