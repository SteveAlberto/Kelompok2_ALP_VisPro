import 'dart:convert';

import 'package:c_metric/data/services/storage_service.dart';
import 'package:c_metric/domain/models/company_profile.dart';
import 'package:c_metric/domain/models/emission_category.dart';
import 'package:c_metric/domain/models/emission_factor.dart';
import 'package:c_metric/domain/models/emission_item.dart';
import 'package:c_metric/domain/models/recommendation.dart';

class MockAccountRecord {
  final String email;
  String password;
  bool profileCompleted;
  CompanyProfile profile;
  final List<EmissionItem> items;
  final Map<String, String> categoryStatuses;
  final double? changeVsPreviousYearPercent;

  MockAccountRecord({
    required this.email,
    required this.password,
    required this.profileCompleted,
    required this.profile,
    required this.items,
    required this.categoryStatuses,
    this.changeVsPreviousYearPercent,
  });
}

class MockDataStore {
  static const String demoCompleteEmail = 'budi.santoso@nusantarakimia.co.id';
  static const String demoNewEmail = 'andi.wijaya@sinarbajamandiri.co.id';

  static const String _tokenPrefix = 'mock_token:';

  final StorageService storageService;
  final Map<String, MockAccountRecord> accounts = {};
  final List<EmissionCategory> categories;
  final List<EmissionFactor> factors;
  final List<RecommendationItem> seedRecommendations;

  int _nextItemId = 200;
  String? _activeEmail;

  MockDataStore({required this.storageService})
      : categories = _buildCategories(),
        factors = _buildFactors(),
        seedRecommendations = _buildRecommendations() {
    _seedAccounts();
  }

  String createTokenForEmail(String email) {
    final encoded = base64UrlEncode(utf8.encode(email.toLowerCase()));
    _activeEmail = email.toLowerCase();
    return '$_tokenPrefix$encoded';
  }

  Future<MockAccountRecord?> resolveActiveAccount() async {
    if (_activeEmail != null && accounts.containsKey(_activeEmail)) {
      return accounts[_activeEmail];
    }

    final authKey = await storageService.loadAuthKey();
    if (authKey != null && authKey.startsWith(_tokenPrefix)) {
      try {
        final decoded = utf8.decode(
          base64Url.decode(authKey.substring(_tokenPrefix.length)),
        );
        if (accounts.containsKey(decoded)) {
          _activeEmail = decoded;
          return accounts[decoded];
        }
      } catch (_) {}
    }

    return null;
  }

  void clearActiveAccount() {
    _activeEmail = null;
  }

  int allocateItemId() {
    _nextItemId += 1;
    return _nextItemId;
  }

  EmissionCategory? findCategory(int categoryId) {
    for (final category in categories) {
      if (category.categoryId == categoryId) {
        return category;
      }
    }
    return null;
  }

  EmissionFactor? findFactor(int factorId) {
    for (final factor in factors) {
      if (factor.factorId == factorId) {
        return factor;
      }
    }
    return null;
  }

  String statusKey(int categoryId, int year) => '$year:$categoryId';

  String getCategoryStatus(
    MockAccountRecord account,
    int categoryId,
    int year,
  ) {
    final saved = account.categoryStatuses[statusKey(categoryId, year)];
    if (saved != null) {
      return saved;
    }
    final hasItems = account.items.any(
      (item) =>
          item.categoryId == categoryId && item.periodStart.startsWith('$year-'),
    );
    return hasItems ? 'draft' : 'not_started';
  }

  double roundTwo(double value) {
    return (value * 100).roundToDouble() / 100;
  }

  double calculateCo2eTon(double quantity, double factor) {
    return roundTwo((quantity * factor) / 1000);
  }

  double? resolveEstimateQuantity({
    required int categoryId,
    required Map<String, dynamic> details,
  }) {
    if (categoryId == 1) {
      final distance = (details['distance_km'] as num?)?.toDouble();
      if (distance == null || distance <= 0) {
        return null;
      }
      return roundTwo(distance * 0.12);
    }
    if (categoryId == 11) {
      final spend = (details['spend_idr'] as num?)?.toDouble();
      if (spend == null || spend <= 0) {
        return null;
      }
      return roundTwo(spend / 25000000);
    }
    if (categoryId == 12) {
      final loadTon = (details['load_ton'] as num?)?.toDouble();
      final distance = (details['distance_km'] as num?)?.toDouble();
      if (loadTon == null || loadTon <= 0 || distance == null || distance <= 0) {
        return null;
      }
      return roundTwo(loadTon * distance);
    }
    return null;
  }

  void _seedAccounts() {
    accounts[demoCompleteEmail] = MockAccountRecord(
      email: demoCompleteEmail,
      password: 'Nusantara2026',
      profileCompleted: true,
      changeVsPreviousYearPercent: -6.4,
      profile: const CompanyProfile(
        companyName: 'PT Nusantara Kimia Industri',
        industrySector: 'Industri Kimia',
        nib: '1234567890123',
        companyAddress:
            'Jl. Industri Raya No. 12, Cikarang Selatan, Kabupaten Bekasi',
        postalCode: '17530',
        email: demoCompleteEmail,
        environmentalDoc: 'AMDAL',
        province: 'Jawa Barat',
        industrialArea: 'Kawasan Industri Cikarang',
        activeFacilities: 2,
        annualCapacityTon: 12500,
        employeeCount: 300,
      ),
      items: [
        const EmissionItem(
          itemId: 101,
          categoryId: 1,
          scope: 1,
          name: 'Armada Operasional Pabrik',
          calculationMethod: 'actual',
          factorId: 1,
          factorName: 'Bensin',
          unit: 'liter',
          quantity: 113766.23,
          periodStart: '2026-01',
          periodEnd: '2026-12',
          dataSource: 'Rekap Kartu BBM Perusahaan',
          details: {
            'vehicle_type': 'mobil_penumpang',
            'unit_count': 12,
            'ownership': 'milik_sendiri',
          },
          co2eTon: 262.80,
        ),
        const EmissionItem(
          itemId: 102,
          categoryId: 3,
          scope: 1,
          name: 'Boiler Utama Jalur Produksi A',
          calculationMethod: 'actual',
          factorId: 5,
          factorName: 'Solar Industri',
          unit: 'liter',
          quantity: 55783.58,
          periodStart: '2026-01',
          periodEnd: '2026-12',
          dataSource: 'Faktur Pembelian Bahan Bakar',
          details: {},
          co2eTon: 149.50,
        ),
        const EmissionItem(
          itemId: 103,
          categoryId: 7,
          scope: 2,
          name: 'Listrik Mesin & Fasilitas Produksi',
          calculationMethod: 'actual',
          factorId: 21,
          factorName: 'Listrik Grid PLN',
          unit: 'kwh',
          quantity: 787816.09,
          periodStart: '2026-01',
          periodEnd: '2026-12',
          dataSource: 'Tagihan PLN Tahunan',
          details: {},
          co2eTon: 685.40,
        ),
        const EmissionItem(
          itemId: 104,
          categoryId: 12,
          scope: 3,
          name: 'Distribusi Produk ke Gudang Regional',
          calculationMethod: 'estimate',
          factorId: 36,
          factorName: 'Truk',
          unit: 'ton-km',
          quantity: 2625396.83,
          periodStart: '2026-01',
          periodEnd: '2026-12',
          dataSource: 'Rekap Surat Jalan Logistik',
          details: {
            'transport_mode': 'truk',
            'load_ton': 875.13,
            'distance_km': 3000,
          },
          co2eTon: 330.80,
        ),
      ],
      categoryStatuses: {
        '2026:1': 'recorded',
        '2026:3': 'draft',
        '2026:7': 'recorded',
        '2026:12': 'recorded',
        '2026:14': 'not_relevant',
      },
    );

    accounts[demoNewEmail] = MockAccountRecord(
      email: demoNewEmail,
      password: 'SinarBaja2026',
      profileCompleted: false,
      changeVsPreviousYearPercent: null,
      profile: const CompanyProfile(
        companyName: 'PT Sinar Baja Mandiri',
        industrySector: 'Industri Baja & Logam',
        nib: '9876543210123',
        companyAddress: 'Jl. Raya Industri No. 88, Gresik, Jawa Timur',
        postalCode: '61121',
        email: demoNewEmail,
      ),
      items: [],
      categoryStatuses: {},
    );
  }

  static List<EmissionCategory> _buildCategories() {
    return const [
      EmissionCategory(
        categoryId: 1,
        scope: 1,
        code: 'kendaraan_operasional',
        name: 'Kendaraan Operasional',
        supportsEstimate: true,
      ),
      EmissionCategory(
        categoryId: 2,
        scope: 1,
        code: 'generator_listrik',
        name: 'Generator Listrik',
        supportsEstimate: false,
      ),
      EmissionCategory(
        categoryId: 3,
        scope: 1,
        code: 'boiler_mesin',
        name: 'Boiler & Mesin Produksi',
        supportsEstimate: false,
      ),
      EmissionCategory(
        categoryId: 4,
        scope: 1,
        code: 'proses_industri',
        name: 'Proses Industri / Manufaktur',
        supportsEstimate: false,
      ),
      EmissionCategory(
        categoryId: 5,
        scope: 1,
        code: 'refrigeran',
        name: 'Kebocoran Refrigeran',
        supportsEstimate: false,
      ),
      EmissionCategory(
        categoryId: 6,
        scope: 2,
        code: 'listrik_kantor',
        name: 'Listrik Kantor',
        supportsEstimate: false,
      ),
      EmissionCategory(
        categoryId: 7,
        scope: 2,
        code: 'listrik_produksi',
        name: 'Listrik Mesin & Fasilitas Produksi',
        supportsEstimate: false,
      ),
      EmissionCategory(
        categoryId: 8,
        scope: 2,
        code: 'listrik_pendingin',
        name: 'Listrik Sistem Pendingin Gedung',
        supportsEstimate: false,
      ),
      EmissionCategory(
        categoryId: 9,
        scope: 2,
        code: 'uap_panas',
        name: 'Pembelian Uap/Panas',
        supportsEstimate: false,
      ),
      EmissionCategory(
        categoryId: 10,
        scope: 2,
        code: 'energi_pendingin',
        name: 'Pembelian Energi Pendinginan',
        supportsEstimate: false,
      ),
      EmissionCategory(
        categoryId: 11,
        scope: 3,
        code: 'barang_jasa',
        name: 'Barang & Jasa yang Dibeli',
        supportsEstimate: true,
      ),
      EmissionCategory(
        categoryId: 12,
        scope: 3,
        code: 'transportasi_distribusi',
        name: 'Transportasi & Distribusi',
        supportsEstimate: true,
      ),
      EmissionCategory(
        categoryId: 13,
        scope: 3,
        code: 'limbah',
        name: 'Limbah Operasional',
        supportsEstimate: false,
      ),
      EmissionCategory(
        categoryId: 14,
        scope: 3,
        code: 'perjalanan_bisnis',
        name: 'Perjalanan Bisnis',
        supportsEstimate: false,
      ),
      EmissionCategory(
        categoryId: 15,
        scope: 3,
        code: 'perjalanan_karyawan',
        name: 'Perjalanan Karyawan',
        supportsEstimate: false,
      ),
    ];
  }

  static List<EmissionFactor> _buildFactors() {
    return const [
      EmissionFactor(
        factorId: 1,
        categoryId: 1,
        name: 'Bensin',
        unit: 'liter',
        factor: 2.31,
        source: 'IPCC 2006 / KLHK',
      ),
      EmissionFactor(
        factorId: 2,
        categoryId: 1,
        name: 'Solar',
        unit: 'liter',
        factor: 2.68,
        source: 'IPCC 2006 / KLHK',
      ),
      EmissionFactor(
        factorId: 3,
        categoryId: 2,
        name: 'Solar Genset',
        unit: 'liter',
        factor: 2.68,
        source: 'IPCC 2006 / KLHK',
      ),
      EmissionFactor(
        factorId: 4,
        categoryId: 2,
        name: 'Gas Alam',
        unit: 'm3',
        factor: 2.02,
        source: 'IPCC 2006',
      ),
      EmissionFactor(
        factorId: 5,
        categoryId: 3,
        name: 'Solar Industri',
        unit: 'liter',
        factor: 2.68,
        source: 'IPCC 2006 / KLHK',
      ),
      EmissionFactor(
        factorId: 6,
        categoryId: 3,
        name: 'Batubara',
        unit: 'kg',
        factor: 2.42,
        source: 'IPCC 2006',
      ),
      EmissionFactor(
        factorId: 7,
        categoryId: 4,
        name: 'Gas LPG Proses',
        unit: 'kg',
        factor: 2.98,
        source: 'IPCC 2006 / KLHK',
      ),
      EmissionFactor(
        factorId: 8,
        categoryId: 5,
        name: 'Refrigeran R-410A',
        unit: 'kg',
        factor: 2088.0,
        source: 'IPCC AR4',
      ),
      EmissionFactor(
        factorId: 20,
        categoryId: 6,
        name: 'Listrik Grid PLN',
        unit: 'kwh',
        factor: 0.87,
        source: 'KESDM',
      ),
      EmissionFactor(
        factorId: 21,
        categoryId: 7,
        name: 'Listrik Grid PLN',
        unit: 'kwh',
        factor: 0.87,
        source: 'KESDM',
      ),
      EmissionFactor(
        factorId: 22,
        categoryId: 8,
        name: 'Listrik Grid PLN',
        unit: 'kwh',
        factor: 0.87,
        source: 'KESDM',
      ),
      EmissionFactor(
        factorId: 23,
        categoryId: 9,
        name: 'Uap Panas Industri',
        unit: 'mmbtu',
        factor: 66.33,
        source: 'EPA / DEFRA',
      ),
      EmissionFactor(
        factorId: 24,
        categoryId: 10,
        name: 'Energi Pendinginan Distrik',
        unit: 'kwh',
        factor: 0.72,
        source: 'DEFRA',
      ),
      EmissionFactor(
        factorId: 31,
        categoryId: 11,
        name: 'Bahan Baku Plastik PP',
        unit: 'ton',
        factor: 1850.0,
        source: 'DEFRA',
      ),
      EmissionFactor(
        factorId: 32,
        categoryId: 11,
        name: 'Kertas Kemasan Industri',
        unit: 'ton',
        factor: 920.0,
        source: 'DEFRA',
      ),
      EmissionFactor(
        factorId: 36,
        categoryId: 12,
        name: 'Truk',
        unit: 'ton-km',
        factor: 0.126,
        source: 'DEFRA',
      ),
      EmissionFactor(
        factorId: 37,
        categoryId: 12,
        name: 'Kapal Kargo',
        unit: 'ton-km',
        factor: 0.016,
        source: 'DEFRA',
      ),
      EmissionFactor(
        factorId: 38,
        categoryId: 13,
        name: 'Limbah Padat ke TPA',
        unit: 'kg',
        factor: 0.58,
        source: 'KLHK / DEFRA',
      ),
      EmissionFactor(
        factorId: 39,
        categoryId: 14,
        name: 'Penerbangan Domestik',
        unit: 'km',
        factor: 0.18,
        source: 'DEFRA',
      ),
      EmissionFactor(
        factorId: 40,
        categoryId: 15,
        name: 'Mobil Karyawan',
        unit: 'km',
        factor: 0.17,
        source: 'DEFRA',
      ),
    ];
  }

  static List<RecommendationItem> _buildRecommendations() {
    return const [
      RecommendationItem(
        recommendationId: 1,
        scope: 2,
        priority: 'high',
        status: 'in_progress',
        title: 'Pemasangan PLTS Atap untuk 30% Beban Listrik Pabrik',
        description:
            'Listrik pabrik menyumbang 48% dari total emisi Anda. Mengalihkan sebagian daya siang hari ke panel surya menurunkan ketergantungan listrik PLN secara signifikan.',
        potentialReductionTon: 165.0,
      ),
      RecommendationItem(
        recommendationId: 2,
        scope: 2,
        priority: 'medium',
        status: 'recommended',
        title: 'Audit Pencahayaan LED & Sensor Otomatis HVAC Gudang',
        description:
            'Mengganti lampu konvensional dengan LED industri serta memasang pengatur suhu otomatis di area kantor dan penyimpanan.',
        potentialReductionTon: 42.0,
      ),
      RecommendationItem(
        recommendationId: 3,
        scope: 1,
        priority: 'medium',
        status: 'evaluating',
        title: 'Pemeliharaan Berkala Boiler & Efisiensi Pembakaran',
        description:
            'Kalibrasi rasio udara-bahan bakar pada boiler produksi setiap kuartal untuk menjaga efisiensi termal dan mengurangi pemborosan solar.',
        potentialReductionTon: 36.5,
      ),
      RecommendationItem(
        recommendationId: 4,
        scope: 3,
        priority: 'low',
        status: 'recommended',
        title: 'Pemilahan Limbah Industri & Kemitraan Daur Ulang',
        description:
            'Mengurangi volume limbah padat yang berakhir di TPA melalui program daur ulang kemasan dan material sisa bersama mitra lokal.',
        potentialReductionTon: 30.0,
      ),
    ];
  }
}
