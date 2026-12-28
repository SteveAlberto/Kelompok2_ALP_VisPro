import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/domain/models/company_profile.dart';
import 'package:c_metric/ui/shared/app_snack_bar.dart';
import 'package:c_metric/ui/shared/primary_button.dart';
import 'package:flutter/material.dart';

class ProfileSetupScreen extends StatefulWidget {
  final Dependencies dependencies;

  const ProfileSetupScreen({
    super.key,
    required this.dependencies,
  });

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  bool _isSaving = false;

  Future<void> _completeQuickSetup() async {
    setState(() => _isSaving = true);
    final profileResult = await widget.dependencies.profileRepository.getProfile();
    if (!mounted) {
      return;
    }

    if (profileResult.isFailure || profileResult.data == null) {
      setState(() => _isSaving = false);
      if (profileResult.isUnauthorized) {
        await widget.dependencies.sessionController.handleUnauthorized();
        return;
      }
      AppSnackBar.showError(context, profileResult.message);
      return;
    }

    final current = profileResult.data!;
    final updated = CompanyProfile(
      companyName: current.companyName,
      industrySector: current.industrySector,
      picName: current.picName,
      email: current.email,
      nib: '9876543210123',
      environmentalDoc: 'UKL-UPL',
      province: 'Jawa Timur',
      industrialArea: 'Kawasan Industri Gresik',
      activeFacilities: 1,
      annualCapacityTon: 4500,
      employeeCount: 120,
    );

    final saveResult =
        await widget.dependencies.profileRepository.saveProfile(updated);
    if (!mounted) {
      return;
    }
    setState(() => _isSaving = false);

    if (saveResult.isFailure) {
      AppSnackBar.showError(context, saveResult.message);
      return;
    }

    await widget.dependencies.authRepository.markProfileCompleted(
      companyName: updated.companyName,
    );
    widget.dependencies.sessionController.onProfileCompleted(
      companyName: updated.companyName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final companyName =
        widget.dependencies.sessionController.session?.companyName ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Lengkapi Profil Perusahaan')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.business_rounded,
                    color: AppTheme.primary,
                    size: 40,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Selamat datang, $companyName',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Data profil dibutuhkan untuk menyesuaikan faktor emisi listrik sesuai provinsi dan menghitung intensitas emisi per karyawan. Formulir lengkap akan dikerjakan di tahap fitur profil.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: 'Lanjutkan dengan Data Contoh',
                    isLoading: _isSaving,
                    onPressed: _completeQuickSetup,
                  ),
                  const SizedBox(height: 10),
                  PrimaryButton(
                    label: 'Keluar',
                    isOutlined: true,
                    onPressed: _isSaving
                        ? null
                        : () => widget.dependencies.sessionController.logout(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
