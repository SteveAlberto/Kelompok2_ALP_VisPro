import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/domain/models/company_profile.dart';
import 'package:c_metric/ui/shared/app_snack_bar.dart';
import 'package:c_metric/ui/shared/loading_view.dart';
import 'package:c_metric/ui/shared/primary_button.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  final Dependencies dependencies;

  const ProfileScreen({
    super.key,
    required this.dependencies,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  CompanyProfile? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    final result = await widget.dependencies.profileRepository.getProfile();
    if (!mounted) {
      return;
    }
    if (result.isFailure) {
      setState(() => _isLoading = false);
      if (result.isUnauthorized) {
        await widget.dependencies.sessionController.handleUnauthorized();
        return;
      }
      AppSnackBar.showError(context, result.message);
      return;
    }
    setState(() {
      _profile = result.data;
      _isLoading = false;
    });
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: const Text(
          'Anda perlu masuk kembali untuk melihat dan mencatat data emisi perusahaan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Keluar',
              style: TextStyle(color: AppTheme.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await widget.dependencies.sessionController.logout();
    }
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Perusahaan')),
      body: _isLoading
          ? const LoadingView(message: 'Memuat profil perusahaan...')
          : RefreshIndicator(
              onRefresh: _loadProfile,
              child: ListView(
                padding: const EdgeInsets.all(AppTheme.pagePadding),
                children: [
                  if (_profile != null) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _profile!.companyName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _profile!.industrySector,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Divider(),
                            _infoRow('Email', _profile!.email),
                            _infoRow('NIB', _profile!.nib),
                            _infoRow('Alamat', _profile!.companyAddress),
                            _infoRow('Kode Pos', _profile!.postalCode),
                            _infoRow(
                              'Dokumen Lingkungan',
                              _profile!.environmentalDoc ?? 'Belum diisi',
                            ),
                            _infoRow(
                              'Provinsi',
                              _profile!.province ?? 'Belum diisi',
                            ),
                            _infoRow(
                              'Kawasan Industri',
                              _profile!.industrialArea ?? 'Belum diisi',
                            ),
                            _infoRow(
                              'Jumlah Karyawan',
                              _profile!.employeeCount != null
                                  ? '${_profile!.employeeCount} orang'
                                  : 'Belum diisi',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  PrimaryButton(
                    label: 'Keluar dari Akun',
                    isOutlined: true,
                    color: AppTheme.danger,
                    icon: Icons.logout_rounded,
                    onPressed: _confirmLogout,
                  ),
                ],
              ),
            ),
    );
  }
}
