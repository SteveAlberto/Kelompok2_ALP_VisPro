import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/domain/models/recommendation.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:c_metric/ui/shared/primary_button.dart';
import 'package:c_metric/ui/shared/status_badge.dart';
import 'package:flutter/material.dart';

class RecommendationCard extends StatelessWidget {
  final RecommendationItem item;
  final bool isSavedLocally;
  final VoidCallback onActionTap;

  const RecommendationCard({
    super.key,
    required this.item,
    this.isSavedLocally = false,
    required this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    final isRecommended = item.status == 'recommended';
    final actionLabel = AppMessages.recommendationActionLabel(item.status);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                StatusBadge.priority(item.priority),
                StatusBadge.recommendationStatus(item.status),
                StatusBadge(
                  label: AppMessages.scopeShortLabel(item.scope),
                  textColor: AppTheme.textSecondary,
                  backgroundColor: AppTheme.background,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              item.title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
                height: 1.3,
              ),
            ),
            if (item.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                item.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                  height: 1.45,
                ),
              ),
            ],
            if (item.potentialReductionTon != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.trending_down_rounded,
                      size: 18,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Potensi penghematan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      NumberFormatter.reductionTons(
                        item.potentialReductionTon!,
                      ),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (isSavedLocally) ...[
              const SizedBox(height: 8),
              const Row(
                children: [
                  Icon(
                    Icons.smartphone_rounded,
                    size: 14,
                    color: AppTheme.textSecondary,
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Status rencana disimpan sementara di perangkat ini.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            PrimaryButton(
              label: actionLabel,
              isOutlined: !isRecommended,
              icon: isRecommended
                  ? Icons.play_arrow_rounded
                  : Icons.visibility_outlined,
              onPressed: onActionTap,
            ),
          ],
        ),
      ),
    );
  }
}