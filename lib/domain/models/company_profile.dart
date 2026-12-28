class CompanyProfile {
  final String companyName;
  final String industrySector;
  final String picName;
  final String email;
  final String? nib;
  final String? environmentalDoc;
  final String? province;
  final String? industrialArea;
  final int? activeFacilities;
  final double? annualCapacityTon;
  final int? employeeCount;

  const CompanyProfile({
    required this.companyName,
    required this.industrySector,
    required this.picName,
    required this.email,
    this.nib,
    this.environmentalDoc,
    this.province,
    this.industrialArea,
    this.activeFacilities,
    this.annualCapacityTon,
    this.employeeCount,
  });

  factory CompanyProfile.fromJson(Map<String, dynamic> json) {
    return CompanyProfile(
      companyName: (json['company_name'] as String?) ?? '',
      industrySector: (json['industry_sector'] as String?) ?? '',
      picName: (json['pic_name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      nib: json['nib'] as String?,
      environmentalDoc: json['environmental_doc'] as String?,
      province: json['province'] as String?,
      industrialArea: json['industrial_area'] as String?,
      activeFacilities: (json['active_facilities'] as num?)?.toInt(),
      annualCapacityTon: (json['annual_capacity_ton'] as num?)?.toDouble(),
      employeeCount: (json['employee_count'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'company_name': companyName,
      'industry_sector': industrySector,
      'pic_name': picName,
      'email': email,
      'nib': nib,
      'environmental_doc': environmentalDoc,
      'province': province,
      'industrial_area': industrialArea,
      'active_facilities': activeFacilities,
      'annual_capacity_ton': annualCapacityTon,
      'employee_count': employeeCount,
    };
  }

  Map<String, dynamic> toSavePayload() {
    return {
      'company_name': companyName,
      'industry_sector': industrySector,
      'nib': nib,
      'environmental_doc': environmentalDoc,
      'province': province,
      'industrial_area': industrialArea,
      'active_facilities': activeFacilities,
      'annual_capacity_ton': annualCapacityTon,
      'employee_count': employeeCount,
    };
  }

  CompanyProfile copyWith({
    String? companyName,
    String? industrySector,
    String? picName,
    String? email,
    String? nib,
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
      picName: picName ?? this.picName,
      email: email ?? this.email,
      nib: nib ?? this.nib,
      environmentalDoc: environmentalDoc ?? this.environmentalDoc,
      province: province ?? this.province,
      industrialArea: industrialArea ?? this.industrialArea,
      activeFacilities: activeFacilities ?? this.activeFacilities,
      annualCapacityTon: annualCapacityTon ?? this.annualCapacityTon,
      employeeCount: employeeCount ?? this.employeeCount,
    );
  }
}
