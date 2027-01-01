import 'package:flutter/material.dart';

class ProfileDetailItem {
  final String label;
  final String value;

  const ProfileDetailItem({
    required this.label,
    required this.value,
  });
}

class ProfileDetailCard extends StatelessWidget {
  final String? title;
  final List<ProfileDetailItem> items;
  final String? environmentalDoc;
  final bool wrappedInCard;

  const ProfileDetailCard({
    super.key,
    this.title,
    required this.items,
    this.environmentalDoc,
    this.wrappedInCard = true,
  });

  Widget _fieldBox(ProfileDetailItem item) {
    final isEmpty = item.value == 'Belum diisi';
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF191C20),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFC2C6D4)),
            ),
            child: Text(
              item.value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isEmpty
                    ? const Color(0xFF6B7280)
                    : const Color(0xFF191C20),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _docBanner(String value) {
    final isEmpty = value == 'Belum diisi';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Dokumen lingkungan (AMDAL / UKL-UPL)',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF191C20),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF4FF),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFC2C6D4)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFC2C6D4)),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: Color(0xFF191C20),
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEmpty ? 'Belum dipilih' : value,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isEmpty
                            ? const Color(0xFF6B7280)
                            : const Color(0xFF191C20),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isEmpty
                          ? 'Lengkapi jenis izin lingkungan melalui Edit Profil'
                          : 'Izin lingkungan aktif terdaftar di akun perusahaan',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF44474F),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Text(
            title!,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF3A6566),
            ),
          ),
          const SizedBox(height: 12),
        ],
        for (final item in items) _fieldBox(item),
        if (environmentalDoc != null) _docBanner(environmentalDoc!),
      ],
    );

    if (!wrappedInCard) {
      return content;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC2C6D4)),
      ),
      child: content,
    );
  }
}
