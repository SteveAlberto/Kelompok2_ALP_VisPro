import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/data/repositories/mock_data_store.dart';
import 'package:flutter/material.dart';

class DemoAccountCard extends StatelessWidget {
  final bool isLoading;
  final void Function(String email, String password) onSelectAccount;

  const DemoAccountCard({
    super.key,
    required this.isLoading,
    required this.onSelectAccount,
  });

  Widget _accountTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String email,
    required String password,
  }) {
    return Material(
      color: AppTheme.background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: isLoading ? null : () => onSelectAccount(email, password),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTheme.minButtonHeight),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppTheme.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: AppTheme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Akun Contoh Cepat',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pilih salah satu akun untuk mencoba alur aplikasi:',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            _accountTile(
              icon: Icons.verified_outlined,
              title: 'PT Nusantara Kimia Industri',
              subtitle: 'Profil lengkap & data emisi 2026',
              email: MockDataStore.demoCompleteEmail,
              password: 'Nusantara2026',
            ),
            const SizedBox(height: 8),
            _accountTile(
              icon: Icons.person_add_alt_1_outlined,
              title: 'PT Sinar Baja Mandiri',
              subtitle: 'Akun baru — uji alur lengkapi profil',
              email: MockDataStore.demoNewEmail,
              password: 'SinarBaja2026',
            ),
          ],
        ),
      ),
    );
  }
}
