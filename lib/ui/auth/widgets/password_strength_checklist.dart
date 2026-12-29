import 'package:c_metric/app/app_theme.dart';
import 'package:flutter/material.dart';

class PasswordStrengthChecklist extends StatelessWidget {
  final bool hasMinLength;
  final bool hasUppercase;
  final bool hasNumber;

  const PasswordStrengthChecklist({
    super.key,
    required this.hasMinLength,
    required this.hasUppercase,
    required this.hasNumber,
  });

  Widget _ruleRow(String label, bool isMet) {
    final color = isMet ? AppTheme.primary : AppTheme.textSecondary;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(
            isMet
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 15,
            color: color,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: isMet ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ruleRow('Minimal 8 karakter', hasMinLength),
        _ruleRow('Mengandung huruf besar (A-Z)', hasUppercase),
        _ruleRow('Mengandung angka (0-9)', hasNumber),
      ],
    );
  }
}
