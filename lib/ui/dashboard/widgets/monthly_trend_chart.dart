import 'dart:math' as math;

import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/domain/models/dashboard_data.dart';
import 'package:c_metric/ui/dashboard/dashboard_view_model.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class MonthlyTrendChartCard extends StatelessWidget {
  static const Color _scope1Color = AppTheme.primary;
  static const Color _scope2Color = Color(0xFF0F766E);
  static const Color _scope3Color = AppTheme.warning;

  final List<MonthlyTrendPoint> points;
  final int year;
  final DashboardTrendMode mode;
  final ValueChanged<DashboardTrendMode> onModeChanged;

  const MonthlyTrendChartCard({
    super.key,
    required this.points,
    required this.year,
    required this.mode,
    required this.onModeChanged,
  });

  double _computeMaxY() {
    double maxValue = 0;
    for (final point in points) {
      if (mode == DashboardTrendMode.total) {
        maxValue = math.max(maxValue, point.total);
      } else {
        maxValue = math.max(maxValue, point.scope1);
        maxValue = math.max(maxValue, point.scope2);
        maxValue = math.max(maxValue, point.scope3);
      }
    }
    if (maxValue <= 0) {
      return 10;
    }
    return maxValue * 1.25;
  }

  bool get _isAllZero => points.every((point) => point.total <= 0);

  String _formatAxisNumber(double value) {
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}rb';
    }
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  Widget _modeChip(String label, DashboardTrendMode target) {
    final isActive = mode == target;
    return InkWell(
      onTap: () => onModeChanged(target),
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.primary : AppTheme.background,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isActive ? AppTheme.primary : AppTheme.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: isActive ? Colors.white : AppTheme.textSecondary,
          ),
        ),
      ),
    );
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
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  List<LineChartBarData> _buildLines() {
    if (mode == DashboardTrendMode.total) {
      return [
        LineChartBarData(
          spots: List<FlSpot>.generate(
            points.length,
            (index) => FlSpot(index.toDouble(), points[index].total),
          ),
          isCurved: true,
          preventCurveOverShooting: true,
          color: _scope1Color,
          barWidth: 3,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                _scope1Color.withValues(alpha: 0.2),
                _scope1Color.withValues(alpha: 0.01),
              ],
            ),
          ),
        ),
      ];
    }

    return [
      LineChartBarData(
        spots: List<FlSpot>.generate(
          points.length,
          (index) => FlSpot(index.toDouble(), points[index].scope1),
        ),
        isCurved: true,
        preventCurveOverShooting: true,
        color: _scope1Color,
        barWidth: 2.5,
        dotData: const FlDotData(show: false),
      ),
      LineChartBarData(
        spots: List<FlSpot>.generate(
          points.length,
          (index) => FlSpot(index.toDouble(), points[index].scope2),
        ),
        isCurved: true,
        preventCurveOverShooting: true,
        color: _scope2Color,
        barWidth: 2.5,
        dotData: const FlDotData(show: false),
      ),
      LineChartBarData(
        spots: List<FlSpot>.generate(
          points.length,
          (index) => FlSpot(index.toDouble(), points[index].scope3),
        ),
        isCurved: true,
        preventCurveOverShooting: true,
        color: _scope3Color,
        barWidth: 2.5,
        dotData: const FlDotData(show: false),
      ),
    ];
  }

  String _seriesNameForIndex(int barIndex) {
    if (mode == DashboardTrendMode.total) {
      return 'Total';
    }
    switch (barIndex) {
      case 0:
        return 'Emisi Langsung';
      case 1:
        return 'Listrik & Uap';
      default:
        return 'Aktivitas Lainnya';
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxY = _computeMaxY();
    final yInterval = maxY / 4;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tren Emisi Bulanan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Satuan ton CO₂e · ${NumberFormatter.yearRange(year)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _modeChip('Total', DashboardTrendMode.total),
                    const SizedBox(width: 6),
                    _modeChip('Per Kelompok', DashboardTrendMode.perScope),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: 11,
                  minY: 0,
                  maxY: maxY,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: yInterval,
                    getDrawingHorizontalLine: (_) => const FlLine(
                      color: AppTheme.border,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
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
                        reservedSize: 44,
                        interval: yInterval,
                        getTitlesWidget: (value, meta) {
                          return SideTitleWidget(
                            meta: meta,
                            space: 6,
                            child: Text(
                              _formatAxisNumber(value),
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          final index = value.round();
                          if (index % 2 != 0 || index < 0 || index > 11) {
                            return const SizedBox.shrink();
                          }
                          return SideTitleWidget(
                            meta: meta,
                            space: 6,
                            child: Text(
                              NumberFormatter.monthShortByIndex(index + 1),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineTouchData: LineTouchData(
                    handleBuiltInTouches: true,
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => AppTheme.textPrimary,
                      tooltipBorderRadius: BorderRadius.circular(10),
                      fitInsideHorizontally: true,
                      fitInsideVertically: true,
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final spot = entry.value;
                          final monthLabel = NumberFormatter.monthShortByIndex(
                            spot.x.round() + 1,
                          );
                          final header = idx == 0 ? '$monthLabel $year\n' : '';
                          final series = _seriesNameForIndex(spot.barIndex);
                          return LineTooltipItem(
                            '$header$series: ${NumberFormatter.tonsCo2e(spot.y)}',
                            const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),
                  lineBarsData: _buildLines(),
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (mode == DashboardTrendMode.perScope)
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  _legendItem('Emisi Langsung', _scope1Color),
                  _legendItem('Listrik & Uap', _scope2Color),
                  _legendItem('Aktivitas Lainnya', _scope3Color),
                ],
              )
            else
              _legendItem('Total Emisi Bulanan', _scope1Color),
            if (_isAllZero) ...[
              const SizedBox(height: 8),
              const Text(
                'Belum ada angka tren bulanan pada tahun ini.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
