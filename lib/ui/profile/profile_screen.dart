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
      getProfileUseCase: widget.dependencies.getProfileUseCase,
      saveProfileUseCase: widget.dependencies.saveProfileUseCase,
      logoutUseCase: widget.dependencies.logoutUseCase,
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
      backgroundColor: const Color(0xFFF8F9FF),
      body: SafeArea(
        child: ListenableBuilder(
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
                  padding: const EdgeInsets.all(16),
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
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Profil Perusahaan',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF00561C),
                      letterSpacing: -0.35,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Kelola data identitas, izin lingkungan, dan lokasi operasional perusahaan untuk pelaporan emisi.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF44474F),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFC2C6D4)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ProfileHeaderCard(profile: profile),
                          Padding(
                            padding: const EdgeInsets.all(18),
                            child: ProfileDetailCard(
                              wrappedInCard: false,
                              items: [
                                ProfileDetailItem(
                                  label: 'Nama perusahaan',
                                  value: profile.companyName,
                                ),
                                ProfileDetailItem(
                                  label: 'Sektor industri',
                                  value: profile.industrySector,
                                ),
                                ProfileDetailItem(
                                  label: 'NIB (Nomor Induk Berusaha)',
                                  value: profile.nib,
                                ),
                                ProfileDetailItem(
                                  label: 'Provinsi',
                                  value: _textOrEmpty(profile.province),
                                ),
                                ProfileDetailItem(
                                  label: 'Kawasan industri',
                                  value: _textOrEmpty(profile.industrialArea),
                                ),
                                ProfileDetailItem(
                                  label: 'Kode pos',
                                  value: profile.postalCode,
                                ),
                                ProfileDetailItem(
                                  label: 'Alamat perusahaan',
                                  value: profile.companyAddress,
                                ),
                              ],
                              environmentalDoc:
                                  _textOrEmpty(profile.environmentalDoc),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 14,
                            ),
                            decoration: const BoxDecoration(
                              color: Color(0xFFEFF4FF),
                              border: Border(
                                top: BorderSide(color: Color(0xFFC2C6D4)),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text(
                                  'Perubahan profil tersimpan di akun perusahaan.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF44474F),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                SizedBox(
                                  height: 46,
                                  child: ElevatedButton.icon(
                                    onPressed: _viewModel.isLoggingOut
                                        ? null
                                        : _openEdit,
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 18,
                                    ),
                                    label: const Text(
                                      'Edit Profil',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF004795),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ProfileDetailCard(
                    title: 'Ringkasan Operasional',
                    items: [
                      ProfileDetailItem(
                        label: 'Fasilitas aktif',
                        value: profile.activeFacilities != null
                            ? '${profile.activeFacilities} lokasi'
                            : 'Belum diisi',
                      ),
                      ProfileDetailItem(
                        label: 'Kapasitas tahunan',
                        value: profile.annualCapacityTon != null
                            ? '${NumberFormatter.decimal(profile.annualCapacityTon!)} ton'
                            : 'Belum diisi',
                      ),
                      ProfileDetailItem(
                        label: 'Jumlah karyawan',
                        value: profile.employeeCount != null
                            ? '${profile.employeeCount} orang'
                            : 'Belum diisi',
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed:
                          _viewModel.isLoggingOut ? null : _confirmLogout,
                      icon: _viewModel.isLoggingOut
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppTheme.danger,
                                ),
                              ),
                            )
                          : const Icon(Icons.logout_rounded, size: 18),
                      label: const Text(
                        'Keluar dari Akun',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppTheme.danger,
                        side: const BorderSide(color: AppTheme.danger),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
