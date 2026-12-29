import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/domain/models/category_summary.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:flutter/material.dart';

class ScopeTabs extends StatelessWidget {
  final int selectedScope;
  final ScopeProgress Function(int scope) progressForScope;
  final ValueChanged<int> onScopeSelected;

  const ScopeTabs({
    super.key,
    required this.selectedScope,
    required this.progressForScope,
    required this.onScopeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.neutralSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [1, 2, 3].map((scope) {
          final isSelected = selectedScope == scope;
          final progress = progressForScope(scope);
          final label = AppMessages.scopeShortLabel(scope);

          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => onScopeSelected(scope),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: isSelected
                      ? Border.all(color: AppTheme.border)
                      : Border.all(color: Colors.transparent),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected
                            ? AppTheme.primary
                            : AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primarySoft
                            : AppTheme.surface,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${progress.done}/${progress.total}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}