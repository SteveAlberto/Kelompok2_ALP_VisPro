import 'package:c_metric/domain/models/category_summary.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/calculator/widgets/calculator_style.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:flutter/material.dart';

class CategoryCard extends StatelessWidget {
  final CategorySummaryItem category;
  final bool supportsEstimate;
  final bool isHighlighted;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.supportsEstimate,
    this.isHighlighted = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasData = category.itemsCount > 0;
    final isRecorded = category.status == 'recorded';
    final isDraft = category.status == 'draft';
    final isNotRelevant = category.status == 'not_relevant';

    final Color bgColor;
    final Color borderColor;
    final double borderWidth;
    if (isHighlighted) {
      bgColor = CalculatorPalette.activeCardBg;
      borderColor = CalculatorPalette.brandBlue;
      borderWidth = 1.8;
    } else {
      bgColor = CalculatorPalette.surface;
      borderColor = CalculatorPalette.border;
      borderWidth = 1;
    }

    final Color statusBg;
    final Color statusText;
    if (isRecorded) {
      statusBg = CalculatorPalette.successBg;
      statusText = CalculatorPalette.successText;
    } else if (isDraft) {
      statusBg = CalculatorPalette.warningBg;
      statusText = CalculatorPalette.warningText;
    } else if (isNotRelevant) {
      statusBg = CalculatorPalette.chipBlue;
      statusText = CalculatorPalette.textSecondary;
    } else {
      statusBg = CalculatorPalette.softBlue;
      statusText = CalculatorPalette.textSecondary;
    }

    final summaryLine = hasData
        ? '${category.itemsCount} data · ${NumberFormatter.decimal(category.co2eTon)} ton CO₂e'
        : isNotRelevant
            ? '0 data · 0,00 ton CO₂e'
            : 'Belum ada data';

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 176),
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: borderWidth),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                category.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isHighlighted
                      ? CalculatorPalette.textDeepBlue
                      : CalculatorPalette.textPrimary,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 10),
              CategoryIconMedallion(
                categoryId: category.categoryId,
                size: 56,
              ),
              const SizedBox(height: 10),
              Text(
                summaryLine,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: hasData ? FontWeight.w700 : FontWeight.w500,
                  color: isHighlighted
                      ? CalculatorPalette.textDeepBlue
                      : hasData
                          ? CalculatorPalette.ecoGreen
                          : CalculatorPalette.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 4,
                runSpacing: 4,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      AppMessages.categoryStatusLabel(category.status),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: statusText,
                      ),
                    ),
                  ),
                  if (supportsEstimate)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: CalculatorPalette.chipBlue,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Perkiraan',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: CalculatorPalette.brandBlue,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
