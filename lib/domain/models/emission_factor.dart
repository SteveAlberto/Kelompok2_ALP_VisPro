class EmissionFactor {
  final int factorId;
  final int categoryId;
  final String name;
  final String unit;
  final double factor;
  final String source;

  const EmissionFactor({
    required this.factorId,
    required this.categoryId,
    required this.name,
    required this.unit,
    required this.factor,
    required this.source,
  });

  factory EmissionFactor.fromJson(Map<String, dynamic> json) {
    return EmissionFactor(
      factorId: (json['factor_id'] as num?)?.toInt() ?? 0,
      categoryId: (json['category_id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      unit: (json['unit'] as String?) ?? '',
      factor: (json['factor'] as num?)?.toDouble() ?? 0,
      source: (json['source'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'factor_id': factorId,
      'category_id': categoryId,
      'name': name,
      'unit': unit,
      'factor': factor,
      'source': source,
    };
  }
}
