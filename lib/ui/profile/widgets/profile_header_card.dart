import 'package:c_metric/domain/models/company_profile.dart';
import 'package:flutter/material.dart';

class ProfileHeaderCard extends StatelessWidget {
  final CompanyProfile profile;
  final String subtitle;

  const ProfileHeaderCard({
    super.key,
    required this.profile,
    this.subtitle = 'Informasi Perusahaan & Dokumen Lingkungan',
  });

  bool get _isComplete =>
      (profile.environmentalDoc ?? '').trim().isNotEmpty &&
      (profile.province ?? '').trim().isNotEmpty &&
      (profile.industrialArea ?? '').trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: const BoxDecoration(
        color: Color(0xFFEFF4FF),
        border: Border(
          bottom: BorderSide(color: Color(0xFFC2C6D4)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFC2C6D4)),
            ),
            child: const Icon(
              Icons.factory_outlined,
              color: Color(0xFF191C20),
              size: 20,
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
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF3A6566),
                    letterSpacing: -0.1,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF44474F),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _isComplete
                            ? const Color(0xFFC4F1CC)
                            : const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        _isComplete ? 'Profil Lengkap' : 'Belum Lengkap',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _isComplete
                              ? const Color(0xFF00561C)
                              : const Color(0xFF92400E),
                        ),
                      ),
                    ),
                    Text(
                      profile.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF44474F),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
