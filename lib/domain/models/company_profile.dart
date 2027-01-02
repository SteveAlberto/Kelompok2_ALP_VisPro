class CompanyProfile {
  final String companyName;
  final String industrySector;
  final String nib;
  final String companyAddress;
  final String postalCode;
  final String email;
  final String? environmentalDoc;
  final String? province;
  final String? industrialArea;
  final int? activeFacilities;
  final double? annualCapacityTon;
  final int? employeeCount;

  const CompanyProfile({
    required this.companyName,
    required this.industrySector,
    required this.nib,
    required this.companyAddress,
    required this.postalCode,
    required this.email,
    this.environmentalDoc,
    this.province,
    this.industrialArea,
    this.activeFacilities,
    this.annualCapacityTon,
    this.employeeCount,
  });

  factory CompanyProfile.fromJson(Map<String, dynamic> json) {
    return CompanyProfile(
      companyName: _parseRequiredString(json['company_name']),
      industrySector: _parseRequiredString(json['industry_sector']),
      nib: _parseRequiredString(json['nib']),
      companyAddress: _parseRequiredString(json['company_address']),
      postalCode: _parseRequiredString(json['postal_code']),
      email: _parseRequiredString(json['email']),
      environmentalDoc: _parseNullableString(json['environmental_doc']),
      province: _parseNullableString(json['province']),
      industrialArea: _parseNullableString(json['industrial_area']),
      activeFacilities: _parseNullableInt(json['active_facilities']),
      annualCapacityTon: _parseNullableDouble(json['annual_capacity_ton']),
      employeeCount: _parseNullableInt(json['employee_count']),
    );
  }

  static String _parseRequiredString(dynamic value) {
    if (value == null) {
      return '';
    }
    return value.toString();
  }

  static String? _parseNullableString(dynamic value) {
    if (value == null) {
      return null;
    }
    final text = value.toString().trim();
    if (text.isEmpty) {
      return null;
    }
    return text;
  }

  static int? _parseNullableInt(dynamic value) {
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value.trim());
    }
    return null;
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

  Map<String, dynamic> toJson() {
    return {
      'company_name': companyName,
      'industry_sector': industrySector,
      'nib': nib,
      'company_address': companyAddress,
      'postal_code': postalCode,
      'email': email,
      'environmental_doc': environmentalDoc,
      'province': province,
      'industrial_area': industrialArea,
      'active_facilities': activeFacilities,
      'annual_capacity_ton': annualCapacityTon,
      'employee_count': employeeCount,
    };
  }

  Map<String, dynamic> toSavePayload() {
    final area = (industrialArea ?? '').trim();
    return {
      'company_name': companyName.trim(),
      'industry_sector': industrySector.trim(),
      'nib': nib.trim(),
      'company_address': companyAddress.trim(),
      'postal_code': postalCode.trim(),
      'environmental_doc': (environmentalDoc ?? '').trim(),
      'province': (province ?? '').trim(),
      'industrial_area': area.isEmpty ? null : area,
    };
  }

  CompanyProfile copyWith({
    String? companyName,
    String? industrySector,
    String? nib,
    String? companyAddress,
    String? postalCode,
    String? email,
    String? environmentalDoc,
    String? province,
    String? industrialArea,
    int? activeFacilities,
    double? annualCapacityTon,
    int? employeeCount,
  }) {
    return CompanyProfile(
      companyName: companyName ?? this.companyName,
      industrySector: industrySector ?? this.industrySector,
      nib: nib ?? this.nib,
      companyAddress: companyAddress ?? this.companyAddress,
      postalCode: postalCode ?? this.postalCode,
      email: email ?? this.email,
      environmentalDoc: environmentalDoc ?? this.environmentalDoc,
      province: province ?? this.province,
      industrialArea: industrialArea ?? this.industrialArea,
      activeFacilities: activeFacilities ?? this.activeFacilities,
      annualCapacityTon: annualCapacityTon ?? this.annualCapacityTon,
      employeeCount: employeeCount ?? this.employeeCount,
    );
  }
}
