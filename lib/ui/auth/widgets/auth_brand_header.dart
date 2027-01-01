import 'package:flutter/material.dart';

class AuthBrandHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showTopBar;

  const AuthBrandHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.showTopBar = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!showTopBar) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Color(0xFF00561C),
              letterSpacing: -0.22,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF44474F),
              height: 1.4,
            ),
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFC2C6D4)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Color(0xFF223145),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.air_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'C-Metric',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF191C20),
                letterSpacing: -0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
