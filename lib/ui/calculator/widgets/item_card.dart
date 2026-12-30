import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/domain/models/emission_item.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:c_metric/ui/shared/status_badge.dart';
import 'package:flutter/material.dart';

class ItemCard extends StatelessWidget {
  final EmissionItem item;
  final bool isDeleting;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ItemCard({
    super.key,
    required this.item,
    this.isDeleting = false,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isEstimate = item.calculationMethod == 'estimate';
    final methodLabel =
        AppMessages.calculationMethodLabel(item.calculationMethod);
    final quantityLabel = NumberFormatter.quantity(item.quantity, item.unit);
    final periodLabel = NumberFormatter.periodRange(
      item.periodStart,
      item.periodEnd,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  NumberFormatter.tonsCo2e(item.co2eTon),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                StatusBadge(
                  label: methodLabel,
                  textColor: isEstimate ? AppTheme.warning : AppTheme.primary,
                  backgroundColor:
                      isEstimate ? AppTheme.warningSoft : AppTheme.primarySoft,
                ),
                if (item.factorName.isNotEmpty)
                  StatusBadge(
                    label: item.factorName,
                    textColor: AppTheme.textSecondary,
                    backgroundColor: AppTheme.neutralSoft,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _InfoPair(
                    icon: Icons.scale_outlined,
                    label: quantityLabel,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _InfoPair(
                    icon: Icons.calendar_today_outlined,
                    label: periodLabel,
                  ),
                ),
              ],
            ),
            if (item.dataSource != null && item.dataSource!.isNotEmpty) ...[
              const SizedBox(height: 6),
              _InfoPair(
                icon: Icons.receipt_long_outlined,
                label: item.dataSource!,
              ),
            ],
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: isDeleting ? null : onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Ubah'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                ),
                const SizedBox(width: 4),
                TextButton.icon(
                  onPressed: isDeleting ? null : onDelete,
                  icon: isDeleting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppTheme.danger,
                            ),
                          ),
                        )
                      : const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Hapus'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.danger,
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoPair extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoPair({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppTheme.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}