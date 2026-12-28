import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/ui/shared/empty_state.dart';
import 'package:flutter/material.dart';

class RegisterScreen extends StatelessWidget {
  final Dependencies dependencies;

  const RegisterScreen({
    super.key,
    required this.dependencies,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun Perusahaan')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          child: EmptyState(
            icon: Icons.app_registration_rounded,
            title: 'Halaman Daftar Siap Dibangun',
            message:
                'Kerangka rute pendaftaran sudah aktif. Formulir lengkap akan dikerjakan pada tahap fitur masuk & daftar.',
            actionLabel: 'Kembali ke Halaman Masuk',
            onAction: () => Navigator.of(context).pop(),
          ),
        ),
      ),
    );
  }
}
