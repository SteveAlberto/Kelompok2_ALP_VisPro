import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/ui/profile/profile_edit_screen.dart';
import 'package:c_metric/ui/profile/profile_view_model.dart';
import 'package:c_metric/ui/profile/widgets/profile_detail_card.dart';
import 'package:c_metric/ui/profile/widgets/profile_header_card.dart';
import 'package:c_metric/ui/shared/app_snack_bar.dart';
import 'package:c_metric/ui/shared/empty_state.dart';
import 'package:c_metric/ui/shared/loading_view.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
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
  late final ProfileViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ProfileViewModel(
      profileRepository: widget.dependencies.profileRepository,
      authRepository: widget.dependencies.authRepository,
      sessionController: widget.dependencies.sessionController,
    );
    _viewModel.loadProfile();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openEdit() async {
    final profile = _viewModel.profile;
    if (profile == null) {
      return;
    }
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProfileEditScreen(
          dependencies: widget.dependencies,
          initialProfile: profile,
        ),
      ),
    );
    if (!mounted || updated != true) {
      return;
    }
    await _viewModel.loadProfile();
    if (!mounted) {
      return;
    }
    AppSnackBar.showSuccess(context, 'Profil perusahaan berhasil diperbarui.');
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
      await _viewModel.logout();
    }
  }

  String _textOrEmpty(String? value) {
    final trimmed = (value ?? '').trim();
    return trimmed.isEmpty ? 'Belum diisi' : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Perusahaan')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (_viewModel.isLoading) {
            return const LoadingView(message: 'Memuat profil perusahaan...');
          }

          final profile = _viewModel.profile;
          if (profile == null) {
            return RefreshIndicator(
              onRefresh: _viewModel.loadProfile,
              child: ListView(
                padding: const EdgeInsets.all(AppTheme.pagePadding),
                children: [
                  EmptyState(
                    icon: Icons.cloud_off_rounded,
                    title: 'Profil Belum Bisa Dimuat',
                    message: _viewModel.errorMessage ??
                        'Periksa koneksi lalu coba muat ulang data perusahaan.',
                    actionLabel: 'Muat Ulang',
                    onAction: _viewModel.loadProfile,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _viewModel.loadProfile,
            child: ListView(
              padding: const EdgeInsets.all(AppTheme.pagePadding),
              children: [
                ProfileHeaderCard(profile: profile),
                const SizedBox(height: 14),
                ProfileDetailCard(
                  title: 'Identitas & Alamat',
                  items: [
                    ProfileDetailItem(label: 'Email', value: profile.email),
                    ProfileDetailItem(label: 'NIB', value: profile.nib),
                    ProfileDetailItem(
                      label: 'Alamat Lengkap',
                      value: profile.companyAddress,
                    ),
                    ProfileDetailItem(
                      label: 'Kode Pos',
                      value: profile.postalCode,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ProfileDetailCard(
                  title: 'Lingkungan & Operasional',
                  items: [
                    ProfileDetailItem(
                      label: 'Dokumen Lingkungan',
                      value: _textOrEmpty(profile.environmentalDoc),
                    ),
                    ProfileDetailItem(
                      label: 'Provinsi',
                      value: _textOrEmpty(profile.province),
                    ),
                    ProfileDetailItem(
                      label: 'Kawasan Industri',
                      value: _textOrEmpty(profile.industrialArea),
                    ),
                    ProfileDetailItem(
                      label: 'Fasilitas Aktif',
                      value: profile.activeFacilities != null
                          ? '${profile.activeFacilities} lokasi'
                          : 'Belum diisi',
                    ),
                    ProfileDetailItem(
                      label: 'Kapasitas Tahunan',
                      value: profile.annualCapacityTon != null
                          ? '${NumberFormatter.decimal(profile.annualCapacityTon!)} ton'
                          : 'Belum diisi',
                    ),
                    ProfileDetailItem(
                      label: 'Jumlah Karyawan',
                      value: profile.employeeCount != null
                          ? '${profile.employeeCount} orang'
                          : 'Belum diisi',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: 'Edit Profil',
                  icon: Icons.edit_outlined,
                  onPressed: _viewModel.isLoggingOut ? null : _openEdit,
                ),
                const SizedBox(height: 10),
                PrimaryButton(
                  label: 'Keluar dari Akun',
                  isOutlined: true,
                  color: AppTheme.danger,
                  icon: Icons.logout_rounded,
                  isLoading: _viewModel.isLoggingOut,
                  onPressed: _confirmLogout,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
