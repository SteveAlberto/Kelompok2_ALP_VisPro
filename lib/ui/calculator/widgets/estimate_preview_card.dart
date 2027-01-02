import 'package:c_metric/domain/models/estimate_result.dart';
import 'package:c_metric/ui/calculator/widgets/calculator_style.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:flutter/material.dart';

class EstimatePreviewCard extends StatelessWidget {
  final String categoryName;
  final bool isEstimating;
  final EstimateResult? result;
  final String? hint;
  final String? error;

  const EstimatePreviewCard({
    super.key,
    required this.categoryName,
    required this.isEstimating,
    required this.result,
    this.hint,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = error != null && error!.isNotEmpty;
    final hasResult = result != null && !isEstimating && !hasError;

    final Color bgColor;
    final Color borderColor;
    if (hasError) {
      bgColor = CalculatorPalette.warningBg;
      borderColor = CalculatorPalette.warningText.withValues(alpha: 0.35);
    } else {
      bgColor = CalculatorPalette.softBlue;
      borderColor = CalculatorPalette.border;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: isEstimating
          ? const Row(
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      CalculatorPalette.brandBlue,
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Menghitung perkiraan emisi...',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: CalculatorPalette.textSecondary,
                    ),
                  ),
                ),
              ],
            )
          : hasError
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: CalculatorPalette.warningText,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        error!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: CalculatorPalette.warningText,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                )
              : hasResult
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                'Perkiraan Emisi $categoryName',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: CalculatorPalette.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              NumberFormatter.tonsCo2e(result!.co2eTon),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: CalculatorPalette.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Aktivitas: ${NumberFormatter.quantity(result!.quantity, result!.unit)} · Faktor: ${NumberFormatter.factor(result!.factor, result!.unit)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: CalculatorPalette.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Text(
                            hint ??
                                'Isi jumlah atau rincian perkiraan untuk melihat hasil emisi otomatis.',
                            style: const TextStyle(
                              fontSize: 13,
                              color: CalculatorPalette.textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          '0,00 ton CO₂e',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: CalculatorPalette.textSecondary,
                          ),
                        ),
                      ],
                    ),
    );
  }
}
