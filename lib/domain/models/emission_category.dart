class EmissionCategory {
  static const Set<int> estimateSupportedIds = {1, 11, 12};

  final int categoryId;
  final int scope;
  final String code;
  final String name;
  final bool supportsEstimate;

  const EmissionCategory({
    required this.categoryId,
    required this.scope,
    required this.code,
    required this.name,
    required this.supportsEstimate,
  });

  factory EmissionCategory.fromJson(Map<String, dynamic> json) {
    final categoryId = (json['category_id'] as num?)?.toInt() ?? 0;
    final rawSupportsEstimate = json['supports_estimate'];
    final supportsEstimate = rawSupportsEstimate is bool
        ? rawSupportsEstimate
        : estimateSupportedIds.contains(categoryId);

    return EmissionCategory(
      categoryId: categoryId,
      scope: (json['scope'] as num?)?.toInt() ?? 1,
      code: (json['code'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      supportsEstimate: supportsEstimate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'scope': scope,
      'code': code,
      'name': name,
      'supports_estimate': supportsEstimate,
    };
  }
}
