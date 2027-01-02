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
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String email,
    required String password,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: isLoading ? null : () => onSelectAccount(email, password),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFC2C6D4)),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 18),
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
                        color: Color(0xFF191C20),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF44474F),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: Color(0xFF004795),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC2C6D4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Akun Contoh Cepat',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF3A6566),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Pilih salah satu akun untuk mencoba alur aplikasi:',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF44474F),
            ),
          ),
          const SizedBox(height: 12),
          _accountTile(
            icon: Icons.verified_outlined,
            iconBg: const Color(0xFFEFF4FF),
            iconColor: const Color(0xFF004795),
            title: 'PT Nusantara Kimia Industri',
            subtitle: 'Profil lengkap & data emisi 2026',
            email: MockDataStore.demoCompleteEmail,
            password: 'Nusantara2026',
          ),
          const SizedBox(height: 8),
          _accountTile(
            icon: Icons.person_add_alt_1_outlined,
            iconBg: const Color(0xFFE8ECF2),
            iconColor: const Color(0xFF223145),
            title: 'PT Sinar Baja Mandiri',
            subtitle: 'Akun baru — uji alur lengkapi profil',
            email: MockDataStore.demoNewEmail,
            password: 'SinarBaja2026',
          ),
        ],
      ),
    );
  }
}
