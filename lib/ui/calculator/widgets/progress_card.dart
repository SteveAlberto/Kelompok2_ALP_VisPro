import 'package:c_metric/domain/models/category_summary.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/calculator/widgets/calculator_style.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:flutter/material.dart';

class ProgressCard extends StatelessWidget {
  final int scope;
  final int year;
  final ScopeProgress progress;
  final double scopeTotalCo2e;
  final double yearTotalCo2e;

  const ProgressCard({
    super.key,
    required this.scope,
    required this.year,
    required this.progress,
    required this.scopeTotalCo2e,
    required this.yearTotalCo2e,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = progress.total > 0
        ? (progress.done / progress.total).clamp(0.0, 1.0)
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Progres pengisian (${progress.done} / ${progress.total} kategori)',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: CalculatorPalette.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 10,
            backgroundColor: CalculatorPalette.progressTrack,
            valueColor: const AlwaysStoppedAnimation<Color>(
              CalculatorPalette.brandBlue,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: CalculatorPalette.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: CalculatorPalette.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppMessages.scopeLabel(scope),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: CalculatorPalette.tealHeading,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppMessages.scopeSubtitle(scope),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: CalculatorPalette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    NumberFormatter.tonsCo2e(scopeTotalCo2e),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: CalculatorPalette.ecoGreen,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Total $year: ${NumberFormatter.decimal(yearTotalCo2e)} t',
                    style: const TextStyle(
                      fontSize: 11,
                      color: CalculatorPalette.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
