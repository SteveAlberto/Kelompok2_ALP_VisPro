import 'package:flutter/material.dart';

class CalculatorPalette {
  static const Color pageBg = Color(0xFFF8F9FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFC2C6D4);
  static const Color divider = Color(0xFFE2E6F0);
  static const Color brandBlue = Color(0xFF004795);
  static const Color softBlue = Color(0xFFEFF4FF);
  static const Color chipBlue = Color(0xFFE6EEFF);
  static const Color activeCardBg = Color(0x80D6E3FF);
  static const Color ecoGreen = Color(0xFF00561C);
  static const Color ecoCircleTop = Color(0xFF5CCB6E);
  static const Color ecoCircleBottom = Color(0xFF28964A);
  static const Color ecoHalo = Color(0xFFE4F6E8);
  static const Color tealHeading = Color(0xFF3A6566);
  static const Color textPrimary = Color(0xFF191C20);
  static const Color textSecondary = Color(0xFF44474F);
  static const Color textDeepBlue = Color(0xFF001B3E);
  static const Color progressTrack = Color(0xFFDEE2F0);
  static const Color danger = Color(0xFFBA1A1A);
  static const Color dangerSoft = Color(0xFFFFDAD5);
  static const Color warningBg = Color(0xFFFFDEA8);
  static const Color warningText = Color(0xFF311B00);
  static const Color successBg = Color(0xFFC4F1CC);
  static const Color successText = Color(0xFF002108);
  static const Color infoBg = Color(0xFFBDEBEC);
  static const Color infoText = Color(0xFF002021);
}

class CalculatorPageBanner extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const CalculatorPageBanner({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFD8F0E2),
            Color(0xFFEBF4FF),
            Color(0xFFE2F2FF),
          ],
        ),
        border: Border(
          bottom: BorderSide(color: CalculatorPalette.border),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: -18,
            top: -16,
            child: Icon(
              Icons.eco_rounded,
              size: 92,
              color: CalculatorPalette.ecoGreen.withValues(alpha: 0.12),
            ),
          ),
          Positioned(
            right: -12,
            bottom: -20,
            child: Icon(
              Icons.cloud_outlined,
              size: 96,
              color: CalculatorPalette.brandBlue.withValues(alpha: 0.08),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: CalculatorPalette.ecoGreen,
                            letterSpacing: -0.3,
                          ),
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: CalculatorPalette.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 10),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CategoryIconMedallion extends StatelessWidget {
  final int categoryId;
  final double size;

  const CategoryIconMedallion({
    super.key,
    required this.categoryId,
    this.size = 56,
  });

  static IconData iconForCategory(int categoryId) {
    switch (categoryId) {
      case 1:
        return Icons.directions_car_filled_rounded;
      case 2:
        return Icons.electrical_services_rounded;
      case 3:
        return Icons.precision_manufacturing_rounded;
      case 4:
        return Icons.factory_rounded;
      case 5:
        return Icons.ac_unit_rounded;
      case 6:
        return Icons.apartment_rounded;
      case 7:
        return Icons.bolt_rounded;
      case 8:
        return Icons.hvac_rounded;
      case 9:
        return Icons.local_fire_department_rounded;
      case 10:
        return Icons.severe_cold_rounded;
      case 11:
        return Icons.inventory_2_rounded;
      case 12:
        return Icons.local_shipping_rounded;
      case 13:
        return Icons.delete_sweep_rounded;
      case 14:
        return Icons.flight_takeoff_rounded;
      case 15:
        return Icons.commute_rounded;
      default:
        return Icons.eco_rounded;
    }
  }

  static int stepInScope(int categoryId) {
    return ((categoryId - 1) % 5) + 1;
  }

  static String descriptionForCategory(int categoryId) {
    switch (categoryId) {
      case 1:
        return 'Catat emisi bahan bakar dari kendaraan milik atau kendali operasional perusahaan.';
      case 2:
        return 'Catat pemakaian bahan bakar generator listrik cadangan atau utama perusahaan.';
      case 3:
        return 'Catat pemakaian bahan bakar pada boiler, tungku, dan mesin produksi.';
      case 4:
        return 'Catat emisi langsung dari proses kimia atau manufaktur di fasilitas pabrik.';
      case 5:
        return 'Catat pengisian ulang atau kebocoran refrigeran dari sistem pendingin.';
      case 6:
        return 'Catat pemakaian listrik PLN untuk area perkantoran dan fasilitas umum.';
      case 7:
        return 'Catat pemakaian listrik untuk mesin pabrik dan jalur produksi utama.';
      case 8:
        return 'Catat pemakaian listrik khusus untuk sistem tata udara dan pendingin gedung.';
      case 9:
        return 'Catat pembelian energi uap atau panas dari pihak penyedia luar.';
      case 10:
        return 'Catat pembelian energi pendinginan distrik dari pihak penyedia luar.';
      case 11:
        return 'Catat pembelian bahan baku, kemasan, dan jasa penunjang operasional.';
      case 12:
        return 'Catat pengiriman bahan baku dan distribusi produk oleh pihak logistik.';
      case 13:
        return 'Catat volume limbah padat atau cair operasional yang diolah atau dibuang.';
      case 14:
        return 'Catat perjalanan dinas karyawan menggunakan pesawat, kereta, atau kendaraan.';
      case 15:
        return 'Catat perkiraan perjalanan pulang-pergi harian karyawan ke lokasi kerja.';
      default:
        return 'Catat data aktivitas perusahaan untuk menghitung emisi karbon secara akurat.';
    }
  }

  static String noticeForCategory(int categoryId) {
    switch (categoryId) {
      case 1:
        return 'Kendaraan pihak ketiga dan perjalanan karyawan dihitung di Aktivitas Lainnya.';
      case 11:
        return 'Anda bisa mengisi berat langsung atau menggunakan perkiraan otomatis dari nilai pembelian.';
      case 12:
        return 'Gunakan perkiraan otomatis dari berat muatan × jarak tempuh jika data ton-km belum tersedia.';
      default:
        return 'Siapkan catatan tagihan, faktur, atau rekap bulanan agar hasil perhitungan akurat.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.1),
      decoration: const BoxDecoration(
        color: CalculatorPalette.ecoHalo,
        shape: BoxShape.circle,
      ),
      child: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              CalculatorPalette.ecoCircleTop,
              CalculatorPalette.ecoCircleBottom,
            ],
          ),
        ),
        child: Icon(
          iconForCategory(categoryId),
          size: size * 0.46,
          color: Colors.white,
        ),
      ),
    );
  }
}
