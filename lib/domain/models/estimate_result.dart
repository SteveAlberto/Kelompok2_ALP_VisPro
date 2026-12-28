class EstimateResult {
  final double quantity;
  final String unit;
  final double factor;
  final double co2eTon;

  const EstimateResult({
    required this.quantity,
    required this.unit,
    required this.factor,
    required this.co2eTon,
  });

  factory EstimateResult.fromJson(Map<String, dynamic> json) {
    return EstimateResult(
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      unit: (json['unit'] as String?) ?? '',
      factor: (json['factor'] as num?)?.toDouble() ?? 0,
      co2eTon: (json['co2e_ton'] as num?)?.toDouble() ?? 0,
    );
  }
}
