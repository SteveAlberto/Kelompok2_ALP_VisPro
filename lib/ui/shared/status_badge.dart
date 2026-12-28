import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color textColor;
  final Color backgroundColor;

  const StatusBadge({
    super.key,
    required this.label,
    required this.textColor,
    required this.backgroundColor,
  });

  factory StatusBadge.categoryStatus(String status, {Key? key}) {
    switch (status) {
      case 'recorded':
        return StatusBadge(
          key: key,
          label: AppMessages.categoryStatusLabel(status),
          textColor: AppTheme.primary,
          backgroundColor: AppTheme.primarySoft,
        );
      case 'draft':
        return StatusBadge(
          key: key,
          label: AppMessages.categoryStatusLabel(status),
          textColor: AppTheme.warning,
          backgroundColor: AppTheme.warningSoft,
        );
      case 'not_relevant':
        return StatusBadge(
          key: key,
          label: AppMessages.categoryStatusLabel(status),
          textColor: AppTheme.textSecondary,
          backgroundColor: AppTheme.neutralSoft,
        );
      default:
        return StatusBadge(
          key: key,
          label: AppMessages.categoryStatusLabel(status),
          textColor: AppTheme.textSecondary,
          backgroundColor: AppTheme.neutralSoft,
        );
    }
  }

  factory StatusBadge.priority(String priority, {Key? key}) {
    switch (priority) {
      case 'high':
        return StatusBadge(
          key: key,
          label: AppMessages.priorityLabel(priority),
          textColor: AppTheme.danger,
          backgroundColor: AppTheme.dangerSoft,
        );
      case 'medium':
        return StatusBadge(
          key: key,
          label: AppMessages.priorityLabel(priority),
          textColor: AppTheme.warning,
          backgroundColor: AppTheme.warningSoft,
        );
      default:
        return StatusBadge(
          key: key,
          label: AppMessages.priorityLabel(priority),
          textColor: AppTheme.primary,
          backgroundColor: AppTheme.primarySoft,
        );
    }
  }

  factory StatusBadge.recommendationStatus(String status, {Key? key}) {
    switch (status) {
      case 'in_progress':
        return StatusBadge(
          key: key,
          label: AppMessages.recommendationStatusLabel(status),
          textColor: AppTheme.primary,
          backgroundColor: AppTheme.primarySoft,
        );
      case 'evaluating':
        return StatusBadge(
          key: key,
          label: AppMessages.recommendationStatusLabel(status),
          textColor: AppTheme.warning,
          backgroundColor: AppTheme.warningSoft,
        );
      default:
        return StatusBadge(
          key: key,
          label: AppMessages.recommendationStatusLabel(status),
          textColor: AppTheme.textSecondary,
          backgroundColor: AppTheme.neutralSoft,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}
