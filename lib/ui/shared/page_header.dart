import 'package:c_metric/app/app_theme.dart';
import 'package:flutter/material.dart';

class PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? trailing;

  const PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFD8F0E2),
            Color(0xFFEBF4FF),
            Color(0xFFE2F2FF),
          ],
        ),
        border: Border(
          bottom: BorderSide(color: AppTheme.border),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: -18,
            top: -16,
            child: Icon(
              Icons.eco_rounded,
              size: 92,
              color: AppTheme.success.withValues(alpha: 0.12),
            ),
          ),
          Positioned(
            right: -12,
            bottom: -20,
            child: Icon(
              Icons.cloud_outlined,
              size: 96,
              color: AppTheme.primary.withValues(alpha: 0.08),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 46),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.success,
                              letterSpacing: -0.3,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.textSecondary,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: 10),
                      trailing!,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PageYearPicker extends StatelessWidget {
  final int selectedYear;
  final List<int> years;
  final ValueChanged<int> onSelected;

  const PageYearPicker({
    super.key,
    required this.selectedYear,
    required this.years,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      initialValue: selectedYear,
      onSelected: onSelected,
      itemBuilder: (context) => years
          .map(
            (year) => PopupMenuItem<int>(
              value: year,
              child: Row(
                children: [
                  Expanded(child: Text('Tahun $year')),
                  if (year == selectedYear)
                    const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: AppTheme.primary,
                    ),
                ],
              ),
            ),
          )
          .toList(),
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 15,
              color: AppTheme.primary,
            ),
            const SizedBox(width: 6),
            Text(
              '$selectedYear',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: AppTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
