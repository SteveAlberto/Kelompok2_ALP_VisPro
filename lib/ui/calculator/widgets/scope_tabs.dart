import 'package:c_metric/domain/models/category_summary.dart';
import 'package:c_metric/ui/calculator/widgets/calculator_style.dart';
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

  String _shortScopeTitle(int scope) {
    switch (scope) {
      case 1:
        return 'Emisi Langsung';
      case 2:
        return 'Listrik & Uap';
      case 3:
        return 'Aktivitas Lain';
      default:
        return 'Aktivitas Lain';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CalculatorPalette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CalculatorPalette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [1, 2, 3].map((scope) {
            final isSelected = selectedScope == scope;
            final progress = progressForScope(scope);

            return Expanded(
              child: InkWell(
                onTap: () => onScopeSelected(scope),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? CalculatorPalette.brandBlue
                        : CalculatorPalette.surface,
                    border: scope > 1
                        ? const Border(
                            left: BorderSide(color: CalculatorPalette.border),
                          )
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Scope $scope',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.85)
                              : CalculatorPalette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _shortScopeTitle(scope),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? Colors.white
                              : CalculatorPalette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.2)
                              : CalculatorPalette.chipBlue,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${progress.done}/${progress.total}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : CalculatorPalette.brandBlue,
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
      ),
    );
  }
}
