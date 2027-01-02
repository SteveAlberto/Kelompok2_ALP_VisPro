import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/domain/models/recommendation.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:flutter/material.dart';

class RecommendationCard extends StatelessWidget {
  static const Color _border = Color(0xFFC2C6D4);
  static const Color _divider = Color(0xFFE2E6F0);
  static const Color _brandBlue = Color(0xFF004795);
  static const Color _softBlue = Color(0xFFEFF4FF);
  static const Color _chipBlue = Color(0xFFE6EEFF);
  static const Color _tealHeading = Color(0xFF3A6566);
  static const Color _textPrimary = Color(0xFF191C20);
  static const Color _textSecondary = Color(0xFF44474F);

  final RecommendationItem item;
  final bool isSavedLocally;
  final VoidCallback onActionTap;

  const RecommendationCard({
    super.key,
    required this.item,
    this.isSavedLocally = false,
    required this.onActionTap,
  });

  Widget _buildPriorityBadge() {
    final Color bg;
    final Color fg;
    switch (item.priority) {
      case 'high':
        bg = const Color(0xFFFFDAD5);
        fg = const Color(0xFF410002);
      case 'medium':
        bg = const Color(0xFFFFDEA8);
        fg = const Color(0xFF311B00);
      default:
        bg = _chipBlue;
        fg = _textPrimary;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'Scope ${item.scope} · ${AppMessages.priorityLabel(item.priority)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    final Color bg;
    final Color fg;
    switch (item.status) {
      case 'in_progress':
        bg = const Color(0xFFC4F1CC);
        fg = const Color(0xFF002108);
      case 'evaluating':
        bg = _chipBlue;
        fg = _textSecondary;
      default:
        bg = const Color(0xFFBDEBEC);
        fg = const Color(0xFF002021);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        AppMessages.recommendationStatusLabel(item.status),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRecommended = item.status == 'recommended';
    final actionLabel = AppMessages.recommendationActionLabel(item.status);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _buildPriorityBadge(),
              _buildStatusBadge(),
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
              color: _textPrimary,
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
                fontSize: 13.5,
                color: _textSecondary,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 14),
          const Divider(color: _divider, height: 1),
          const SizedBox(height: 12),
          if (item.potentialReductionTon != null) ...[
            SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'Potensi penurunan',
                    style: TextStyle(
                      fontSize: 12,
                      color: _textSecondary,
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      NumberFormatter.reductionTons(
                        item.potentialReductionTon!,
                      ),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: _tealHeading,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (isSavedLocally) ...[
            const Row(
              children: [
                Icon(
                  Icons.smartphone_rounded,
                  size: 14,
                  color: _textSecondary,
                ),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Status rencana disimpan sementara di perangkat ini.',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: _textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          SizedBox(
            width: double.infinity,
            child: isRecommended
                ? ElevatedButton.icon(
                    onPressed: onActionTap,
                    icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                    label: Text(
                      actionLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _brandBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size(
                        double.infinity,
                        AppTheme.minButtonHeight,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : OutlinedButton.icon(
                    onPressed: onActionTap,
                    icon: const Icon(
                      Icons.bookmark_added_rounded,
                      size: 18,
                      color: _tealHeading,
                    ),
                    label: Text(
                      actionLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: _softBlue,
                      foregroundColor: _textPrimary,
                      side: const BorderSide(color: _border),
                      minimumSize: const Size(
                        double.infinity,
                        AppTheme.minButtonHeight,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
