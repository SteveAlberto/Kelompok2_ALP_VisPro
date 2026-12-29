import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/domain/models/company_profile.dart';
import 'package:c_metric/ui/shared/status_badge.dart';
import 'package:flutter/material.dart';

class ProfileHeaderCard extends StatelessWidget {
  final CompanyProfile profile;

  const ProfileHeaderCard({
    super.key,
    required this.profile,
  });

  bool get _isComplete =>
      (profile.environmentalDoc ?? '').trim().isNotEmpty &&
      (profile.province ?? '').trim().isNotEmpty &&
      (profile.industrialArea ?? '').trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppTheme.primarySoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.business_rounded,
                color: AppTheme.primary,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.companyName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profile.industrySector,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    profile.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  StatusBadge(
                    label: _isComplete ? 'Profil Lengkap' : 'Belum Lengkap',
                    textColor:
                        _isComplete ? AppTheme.primary : AppTheme.warning,
                    backgroundColor: _isComplete
                        ? AppTheme.primarySoft
                        : AppTheme.warningSoft,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
