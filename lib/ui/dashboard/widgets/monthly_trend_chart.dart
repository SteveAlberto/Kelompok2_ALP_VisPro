import 'dart:math' as math;

import 'package:c_metric/domain/models/dashboard_data.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class MonthlyTrendChartCard extends StatelessWidget {
  static const Color _scope1Color = Color(0xFF223145);
  static const Color _scope2Color = Color(0xFF004795);
  static const Color _scope3Color = Color(0xFF8EA4C8);
  static const Color _selectedGreen = Color(0xFF00561C);
  static const Color _selectedBg = Color(0x59C4F1CC);

  final List<MonthlyTrendPoint> points;
  final int year;
  final int? selectedMonthIndex;
  final ValueChanged<int?> onSelectMonth;

  const MonthlyTrendChartCard({
    super.key,
    required this.points,
    required this.year,
    required this.selectedMonthIndex,
    required this.onSelectMonth,
  });

  double _computeMaxY() {
    double maxValue = 0;
    for (final point in points) {
      final stackedSum = point.scope1 + point.scope2 + point.scope3;
      maxValue = math.max(maxValue, math.max(point.total, stackedSum));
    }
    if (maxValue <= 0) {
      return 40;
    }
    final rawStep = (maxValue * 1.2) / 4;
    final magnitude = math.pow(10, (math.log(rawStep) / math.ln10).floor());
    final normalized = rawStep / magnitude;
    final double niceMultiplier;
    if (normalized <= 1) {
      niceMultiplier = 1;
    } else if (normalized <= 2) {
      niceMultiplier = 2;
    } else if (normalized <= 2.5) {
      niceMultiplier = 2.5;
    } else if (normalized <= 4) {
      niceMultiplier = 4;
    } else if (normalized <= 5) {
      niceMultiplier = 5;
    } else {
      niceMultiplier = 10;
    }
    final niceStep = (niceMultiplier * magnitude).ceilToDouble();
    return niceStep * 4;
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF44474F),
          ),
        ),
      ],
    );
  }

  BarChartGroupData _buildGroup(int index, double maxY) {
    final point = points[index];
    final s1 = point.scope1 > 0 ? point.scope1 : 0.0;
    final s2 = point.scope2 > 0 ? point.scope2 : 0.0;
    final s3 = point.scope3 > 0 ? point.scope3 : 0.0;
    final sum = s1 + s2 + s3;
    final isSelected = selectedMonthIndex == index;

    final stackItems = <BarChartRodStackItem>[];
    if (s1 > 0) {
      stackItems.add(BarChartRodStackItem(0, s1, _scope1Color));
    }
    if (s2 > 0) {
      stackItems.add(BarChartRodStackItem(s1, s1 + s2, _scope2Color));
    }
    if (s3 > 0) {
      stackItems.add(BarChartRodStackItem(s1 + s2, sum, _scope3Color));
    }

    return BarChartGroupData(
      x: index,
      barRods: [
        BarChartRodData(
          toY: sum,
          width: 20,
          color: sum <= 0 ? const Color(0xFFDEE2F0) : _scope1Color,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          borderSide: isSelected
              ? const BorderSide(color: _selectedGreen, width: 2)
              : BorderSide.none,
          rodStackItems: stackItems,
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: maxY,
            color: isSelected ? _selectedBg : Colors.transparent,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxY = _computeMaxY();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC2C6D4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Grafik Tren Emisi Bulanan (tCO₂e)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF3A6566),
              letterSpacing: -0.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Akumulasi emisi karbon per bulan sepanjang tahun $year.',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF44474F),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _legendItem('Emisi Langsung', _scope1Color),
              _legendItem('Listrik & Uap', _scope2Color),
              _legendItem('Aktivitas Lainnya', _scope3Color),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final chartWidth = math.max(constraints.maxWidth, 480.0);
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: chartWidth,
                  height: 220,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: maxY,
                      minY: 0,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: maxY / 4,
                        getDrawingHorizontalLine: (_) => const FlLine(
                          color: Color(0xFFDEE2F0),
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(
                        show: true,
                        border: const Border(
                          bottom: BorderSide(color: Color(0xFFDEE2F0)),
                        ),
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            interval: maxY / 4,
                            getTitlesWidget: (value, meta) {
                              return SideTitleWidget(
                                meta: meta,
                                space: 6,
                                child: Text(
                                  value.round().toString(),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF44474F),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (value, meta) {
                              final index = value.round();
                              if (index < 0 || index > 11) {
                                return const SizedBox.shrink();
                              }
                              final isSelected = selectedMonthIndex == index;
                              return SideTitleWidget(
                                meta: meta,
                                space: 6,
                                child: Text(
                                  NumberFormatter.monthShortByIndex(index + 1),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? _selectedGreen
                                        : const Color(0xFF44474F),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barTouchData: BarTouchData(
                        enabled: true,
                        allowTouchBarBackDraw: true,
                        handleBuiltInTouches: true,
                        touchCallback: (event, response) {
                          if (event is FlTapUpEvent) {
                            final spot = response?.spot;
                            if (spot != null) {
                              onSelectMonth(spot.touchedBarGroupIndex);
                            }
                          }
                        },
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (_) => const Color(0xFF191C20),
                          tooltipBorderRadius: BorderRadius.circular(8),
                          fitInsideHorizontally: true,
                          fitInsideVertically: true,
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            final monthLabel =
                                NumberFormatter.monthShortByIndex(
                              groupIndex + 1,
                            );
                            return BarTooltipItem(
                              '$monthLabel $year\n${NumberFormatter.tonsCo2e(rod.toY)}',
                              const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            );
                          },
                        ),
                      ),
                      barGroups: List<BarChartGroupData>.generate(
                        points.length,
                        (index) => _buildGroup(index, maxY),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Ketuk salah satu bulan pada grafik untuk melihat rincian bulan tersebut di bawah.',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF44474F),
                ),
              ),
              if (selectedMonthIndex != null)
                InkWell(
                  onTap: () => onSelectMonth(null),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF4FF),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: const Color(0xFFC2C6D4)),
                    ),
                    child: Text(
                      'Tampilkan Total Tahun $year',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF004795),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
