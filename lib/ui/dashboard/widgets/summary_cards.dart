import 'package:c_metric/domain/models/dashboard_data.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:flutter/material.dart';

class DashboardSummaryCards extends StatelessWidget {
  final DashboardData dashboard;
  final MonthlyTrendPoint? selectedMonth;
  final double? selectedMonthChangePercent;
  final int completedCategoriesCount;
  final int totalCategoriesCount;
  final VoidCallback onOpenCalculator;

  const DashboardSummaryCards({
    super.key,
    required this.dashboard,
    this.selectedMonth,
    this.selectedMonthChangePercent,
    required this.completedCategoriesCount,
    required this.totalCategoriesCount,
    required this.onOpenCalculator,
  });

  String _selectedMonthName() {
    final point = selectedMonth;
    if (point == null) {
      return '';
    }
    final shortName = NumberFormatter.monthShortFromYearMonth(point.month);
    const fullNames = {
      'Jan': 'Januari',
      'Feb': 'Februari',
      'Mar': 'Maret',
      'Apr': 'April',
      'Mei': 'Mei',
      'Jun': 'Juni',
      'Jul': 'Juli',
      'Agu': 'Agustus',
      'Sep': 'September',
      'Okt': 'Oktober',
      'Nov': 'November',
      'Des': 'Desember',
    };
    return fullNames[shortName] ?? shortName;
  }

  Widget _kpiCard({
    required String title,
    Widget? trailing,
    required String valueText,
    required bool isEmptyValue,
    required String subtitle,
    String? linkLabel,
    VoidCallback? onLinkTap,
    String? footerLabel,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 142),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC2C6D4)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF44474F),
                    height: 1.3,
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 4),
                trailing,
              ],
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 28,
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  valueText,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: isEmptyValue
                        ? const Color(0xFF6B7280)
                        : const Color(0xFF191C20),
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF44474F),
              height: 1.3,
            ),
          ),
          if (linkLabel != null && onLinkTap != null) ...[
            const SizedBox(height: 10),
            InkWell(
              onTap: onLinkTap,
              borderRadius: BorderRadius.circular(4),
              child: Text(
                linkLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF004795),
                  decoration: TextDecoration.underline,
                  decorationColor: Color(0xFF004795),
                ),
              ),
            ),
          ] else if (footerLabel != null) ...[
            const SizedBox(height: 10),
            Text(
              footerLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF00561C),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final point = selectedMonth;
    final isMonthly = point != null;
    final monthName = _selectedMonthName();

    final totalValue = isMonthly ? point.total : dashboard.totalCo2eTon;
    final scope1Value =
        isMonthly ? point.scope1 : dashboard.scopeByNumber(1).co2eTon;
    final scope2Value =
        isMonthly ? point.scope2 : dashboard.scopeByNumber(2).co2eTon;
    final scope3Value =
        isMonthly ? point.scope3 : dashboard.scopeByNumber(3).co2eTon;

    final scope1Share = totalValue > 0
        ? (isMonthly
            ? (scope1Value / totalValue) * 100
            : dashboard.scopeByNumber(1).sharePercent)
        : 0.0;
    final scope2Share = totalValue > 0
        ? (isMonthly
            ? (scope2Value / totalValue) * 100
            : dashboard.scopeByNumber(2).sharePercent)
        : 0.0;
    final scope3Share = totalValue > 0
        ? (isMonthly
            ? (scope3Value / totalValue) * 100
            : dashboard.scopeByNumber(3).sharePercent)
        : 0.0;

    final totalSubtitle = isMonthly
        ? (selectedMonthChangePercent == null
            ? 'Progres $completedCategoriesCount/$totalCategoriesCount kategori'
            : '${selectedMonthChangePercent! <= 0 ? 'Turun' : 'Naik'} ${NumberFormatter.percent(selectedMonthChangePercent!.abs())} dari bulan sebelumnya')
        : (dashboard.changeVsPreviousYearPercent == null
            ? 'Belum ada pembanding tahun lalu'
            : '${dashboard.changeVsPreviousYearPercent! <= 0 ? 'Turun' : 'Naik'} ${NumberFormatter.percent(dashboard.changeVsPreviousYearPercent!.abs())} dari tahun lalu');

    final periodSuffix = isMonthly ? 'bulan $monthName' : 'tahun ${dashboard.year}';

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _kpiCard(
                title: isMonthly
                    ? 'Total bulan $monthName'
                    : 'Total Tahun ${dashboard.year}',
                trailing: const Text(
                  'CO₂e',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF44474F),
                  ),
                ),
                valueText: NumberFormatter.tonsCo2e(totalValue),
                isEmptyValue: false,
                subtitle: totalSubtitle,
                footerLabel: isMonthly
                    ? 'Tampilan rincian bulanan'
                    : 'Progres $completedCategoriesCount/$totalCategoriesCount kategori',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _kpiCard(
                title: AppMessages.scopeShortLabel(1),
                trailing: const Icon(
                  Icons.local_shipping_outlined,
                  size: 16,
                  color: Color(0xFF223145),
                ),
                valueText: scope1Value > 0
                    ? NumberFormatter.tonsCo2e(scope1Value)
                    : 'Belum diisi',
                isEmptyValue: scope1Value <= 0,
                subtitle: scope1Value > 0
                    ? '${NumberFormatter.percent(scope1Share)} dari total $periodSuffix'
                    : 'Menunggu data $periodSuffix',
                linkLabel: 'Lihat Rincian Data',
                onLinkTap: onOpenCalculator,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _kpiCard(
                title: AppMessages.scopeShortLabel(2),
                trailing: const Icon(
                  Icons.bolt_rounded,
                  size: 16,
                  color: Color(0xFF004795),
                ),
                valueText: scope2Value > 0
                    ? NumberFormatter.tonsCo2e(scope2Value)
                    : 'Belum diisi',
                isEmptyValue: scope2Value <= 0,
                subtitle: scope2Value > 0
                    ? '${NumberFormatter.percent(scope2Share)} dari total $periodSuffix'
                    : 'Menunggu data $periodSuffix',
                linkLabel: 'Lihat Rincian Data',
                onLinkTap: onOpenCalculator,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _kpiCard(
                title: AppMessages.scopeShortLabel(3),
                trailing: const Icon(
                  Icons.inventory_2_outlined,
                  size: 16,
                  color: Color(0xFF3A6566),
                ),
                valueText: scope3Value > 0
                    ? NumberFormatter.tonsCo2e(scope3Value)
                    : 'Belum diisi',
                isEmptyValue: scope3Value <= 0,
                subtitle: scope3Value > 0
                    ? '${NumberFormatter.percent(scope3Share)} dari total $periodSuffix'
                    : 'Menunggu data $periodSuffix',
                linkLabel: 'Lihat Rincian Data',
                onLinkTap: onOpenCalculator,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
