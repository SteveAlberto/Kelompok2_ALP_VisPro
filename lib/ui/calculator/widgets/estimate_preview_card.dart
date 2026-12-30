import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/domain/models/estimate_result.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:flutter/material.dart';

class EstimatePreviewCard extends StatelessWidget {
  final bool isEstimating;
  final EstimateResult? result;
  final String? hint;
  final String? error;

  const EstimatePreviewCard({
    super.key,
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
      bgColor = AppTheme.warningSoft;
      borderColor = AppTheme.warning;
    } else if (hasResult) {
      bgColor = AppTheme.primarySoft;
      borderColor = AppTheme.primary;
    } else {
      bgColor = AppTheme.background;
      borderColor = AppTheme.border;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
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
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Menghitung perkiraan emisi...',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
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
                      color: AppTheme.warning,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        error!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textPrimary,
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
                          children: [
                            const Icon(
                              Icons.eco_rounded,
                              size: 18,
                              color: AppTheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Perkiraan Emisi: ${NumberFormatter.tonsCo2e(result!.co2eTon)}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Aktivitas: ${NumberFormatter.quantity(result!.quantity, result!.unit)} · Faktor: ${NumberFormatter.factor(result!.factor, result!.unit)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.calculate_outlined,
                          size: 18,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            hint ??
                                'Isi jumlah atau rincian perkiraan untuk melihat hasil emisi otomatis.',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
    );
  }
}
