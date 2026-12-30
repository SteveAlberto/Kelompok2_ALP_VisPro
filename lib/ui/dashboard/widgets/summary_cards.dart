import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/domain/models/dashboard_data.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:c_metric/ui/shared/status_badge.dart';
import 'package:flutter/material.dart';

class DashboardSummaryCards extends StatelessWidget {
  final DashboardData dashboard;
  final int completedCategoriesCount;
  final int totalCategoriesCount;

  const DashboardSummaryCards({
    super.key,
    required this.dashboard,
    required this.completedCategoriesCount,
    required this.totalCategoriesCount,
  });

  Color _scopeColor(int scope) {
    switch (scope) {
      case 1:
        return AppTheme.primary;
      case 2:
        return const Color(0xFF0F766E);
      default:
        return AppTheme.warning;
    }
  }

  Color _scopeSoftColor(int scope) {
    switch (scope) {
      case 1:
        return AppTheme.primarySoft;
      case 2:
        return const Color(0xFFE6F4F1);
      default:
        return AppTheme.warningSoft;
    }
  }

  IconData _scopeIcon(int scope) {
    switch (scope) {
      case 1:
        return Icons.local_shipping_outlined;
      case 2:
        return Icons.bolt_rounded;
      default:
        return Icons.inventory_2_outlined;
    }
  }

  Widget _buildComparisonBadge() {
    final change = dashboard.changeVsPreviousYearPercent;
    if (change == null) {
      return const StatusBadge(
        label: 'Belum ada pembanding tahun lalu',
        textColor: AppTheme.textSecondary,
        backgroundColor: AppTheme.neutralSoft,
      );
    }

    final isDown = change <= 0;
    final textColor = isDown ? AppTheme.primary : AppTheme.danger;
    final background = isDown ? AppTheme.primarySoft : AppTheme.dangerSoft;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isDown ? Icons.trending_down_rounded : Icons.trending_up_rounded,
            size: 14,
            color: textColor,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              '${NumberFormatter.percent(change, showSign: true)} dibanding tahun lalu',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScopeCard(int scope) {
    final data = dashboard.scopeByNumber(scope);
    final accent = _scopeColor(scope);
    final soft = _scopeSoftColor(scope);
    final ratio = (data.sharePercent / 100).clamp(0.0, 1.0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: soft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_scopeIcon(scope), color: accent, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppMessages.scopeLabel(scope),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppMessages.scopeSubtitle(scope),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      NumberFormatter.tonsCo2e(data.co2eTon),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      NumberFormatter.percent(data.sharePercent),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 6,
                backgroundColor: AppTheme.neutralSoft,
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Total Emisi Tahun Berjalan',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    StatusBadge(
                      label: NumberFormatter.yearRange(dashboard.year),
                      textColor: AppTheme.primary,
                      backgroundColor: AppTheme.primarySoft,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    NumberFormatter.tonsCo2e(dashboard.totalCo2eTon),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _buildComparisonBadge(),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.fact_check_outlined,
                      size: 16,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Progres pengisian: $completedCategoriesCount/$totalCategoriesCount kategori',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        _buildScopeCard(1),
        const SizedBox(height: 10),
        _buildScopeCard(2),
        const SizedBox(height: 10),
        _buildScopeCard(3),
      ],
    );
  }
}
