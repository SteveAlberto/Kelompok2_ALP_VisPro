import 'package:c_metric/domain/models/emission_item.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/calculator/widgets/calculator_style.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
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

    return Container(
      decoration: BoxDecoration(
        color: CalculatorPalette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CalculatorPalette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              color: CalculatorPalette.chipBlue,
              border: Border(
                bottom: BorderSide(color: CalculatorPalette.border),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: CalculatorPalette.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  NumberFormatter.tonsCo2e(item.co2eTon),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: CalculatorPalette.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isEstimate
                            ? CalculatorPalette.warningBg
                            : CalculatorPalette.infoBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        methodLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isEstimate
                              ? CalculatorPalette.warningText
                              : CalculatorPalette.infoText,
                        ),
                      ),
                    ),
                    if (item.factorName.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: CalculatorPalette.softBlue,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: CalculatorPalette.border),
                        ),
                        child: Text(
                          item.factorName,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: CalculatorPalette.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _DetailRow(
                        icon: Icons.scale_outlined,
                        label: quantityLabel,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DetailRow(
                        icon: Icons.calendar_today_outlined,
                        label: periodLabel,
                      ),
                    ),
                  ],
                ),
                if (item.dataSource != null && item.dataSource!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  _DetailRow(
                    icon: Icons.receipt_long_outlined,
                    label: item.dataSource!,
                  ),
                ],
                const SizedBox(height: 12),
                const Divider(color: CalculatorPalette.divider, height: 1),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: isDeleting ? null : onEdit,
                      style: TextButton.styleFrom(
                        foregroundColor: CalculatorPalette.brandBlue,
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Text(
                        'Ubah',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    TextButton(
                      onPressed: isDeleting ? null : onDelete,
                      style: TextButton.styleFrom(
                        foregroundColor: CalculatorPalette.danger,
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: isDeleting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  CalculatorPalette.danger,
                                ),
                              ),
                            )
                          : const Text(
                              'Hapus',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DetailRow({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: CalculatorPalette.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: CalculatorPalette.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
