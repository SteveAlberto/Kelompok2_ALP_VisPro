class EmissionItem {
  final int itemId;
  final int categoryId;
  final int scope;
  final String name;
  final String calculationMethod;
  final int factorId;
  final String factorName;
  final String unit;
  final double quantity;
  final String periodStart;
  final String periodEnd;
  final String? dataSource;
  final Map<String, dynamic> details;
  final double co2eTon;

  const EmissionItem({
    required this.itemId,
    required this.categoryId,
    required this.scope,
    required this.name,
    required this.calculationMethod,
    required this.factorId,
    required this.factorName,
    required this.unit,
    required this.quantity,
    required this.periodStart,
    required this.periodEnd,
    this.dataSource,
    this.details = const {},
    required this.co2eTon,
  });

  factory EmissionItem.fromJson(Map<String, dynamic> json) {
    final rawDetails = json['details'];
    final detailsMap = rawDetails is Map<String, dynamic>
        ? Map<String, dynamic>.from(rawDetails)
        : rawDetails is Map
            ? rawDetails.map((key, value) => MapEntry(key.toString(), value))
            : <String, dynamic>{};

    return EmissionItem(
      itemId: (json['item_id'] as num?)?.toInt() ?? 0,
      categoryId: (json['category_id'] as num?)?.toInt() ?? 0,
      scope: (json['scope'] as num?)?.toInt() ?? 1,
      name: (json['name'] as String?) ?? '',
      calculationMethod: (json['calculation_method'] as String?) ?? 'actual',
      factorId: (json['factor_id'] as num?)?.toInt() ?? 0,
      factorName: (json['factor_name'] as String?) ?? '',
      unit: (json['unit'] as String?) ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      periodStart: (json['period_start'] as String?) ?? '',
      periodEnd: (json['period_end'] as String?) ?? '',
      dataSource: json['data_source'] as String?,
      details: detailsMap,
      co2eTon: (json['co2e_ton'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'item_id': itemId,
      'category_id': categoryId,
      'scope': scope,
      'name': name,
      'calculation_method': calculationMethod,
      'factor_id': factorId,
      'factor_name': factorName,
      'unit': unit,
      'quantity': quantity,
      'period_start': periodStart,
      'period_end': periodEnd,
      'data_source': dataSource,
      'details': details,
      'co2e_ton': co2eTon,
    };
  }

  EmissionItem copyWith({
    int? itemId,
    int? categoryId,
    int? scope,
    String? name,
    String? calculationMethod,
    int? factorId,
    String? factorName,
    String? unit,
    double? quantity,
    String? periodStart,
    String? periodEnd,
    String? dataSource,
    bool clearDataSource = false,
    Map<String, dynamic>? details,
    double? co2eTon,
  }) {
    return EmissionItem(
      itemId: itemId ?? this.itemId,
      categoryId: categoryId ?? this.categoryId,
      scope: scope ?? this.scope,
      name: name ?? this.name,
      calculationMethod: calculationMethod ?? this.calculationMethod,
      factorId: factorId ?? this.factorId,
      factorName: factorName ?? this.factorName,
      unit: unit ?? this.unit,
      quantity: quantity ?? this.quantity,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      dataSource: clearDataSource ? null : (dataSource ?? this.dataSource),
      details: details ?? this.details,
      co2eTon: co2eTon ?? this.co2eTon,
    );
  }
}

class EmissionItemListResponse {
  final int year;
  final double totalCo2eTon;
  final List<EmissionItem> items;

  const EmissionItemListResponse({
    required this.year,
    required this.totalCo2eTon,
    required this.items,
  });

  factory EmissionItemListResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>?) ?? const [];
    return EmissionItemListResponse(
      year: (json['year'] as num?)?.toInt() ?? DateTime.now().year,
      totalCo2eTon: (json['total_co2e_ton'] as num?)?.toDouble() ?? 0,
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(EmissionItem.fromJson)
          .toList(),
    );
  }
}

class ItemMutationResult {
  final EmissionItem? item;
  final String categoryStatus;
  final double categoryCo2eTon;

  const ItemMutationResult({
    this.item,
    required this.categoryStatus,
    required this.categoryCo2eTon,
  });

  factory ItemMutationResult.fromJson(Map<String, dynamic> json) {
    final rawItem = json['item'];
    return ItemMutationResult(
      item: rawItem is Map<String, dynamic>
          ? EmissionItem.fromJson(rawItem)
          : null,
      categoryStatus: (json['category_status'] as String?) ?? 'not_started',
      categoryCo2eTon: (json['category_co2e_ton'] as num?)?.toDouble() ?? 0,
    );
  }
}
