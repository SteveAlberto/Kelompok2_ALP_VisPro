import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/ui/profile/profile_view_model.dart';
import 'package:c_metric/ui/profile/widgets/profile_form_sections.dart';
import 'package:c_metric/ui/shared/app_snack_bar.dart';
import 'package:c_metric/ui/shared/empty_state.dart';
import 'package:c_metric/ui/shared/loading_view.dart';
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
  final _formKey = GlobalKey<FormState>();
  final _companyNameController = TextEditingController();
  final _nibController = TextEditingController();
  final _addressController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _industrialAreaController = TextEditingController();
  late final ProfileViewModel _viewModel;

  String? _selectedSector;
  String? _selectedEnvironmentalDoc;
  String? _selectedProvince;
  String? _environmentalDocError;

  @override
  void initState() {
    super.initState();
    _viewModel = ProfileViewModel(
      profileRepository: widget.dependencies.profileRepository,
      authRepository: widget.dependencies.authRepository,
      sessionController: widget.dependencies.sessionController,
    );
    _loadInitialProfile();
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _nibController.dispose();
    _addressController.dispose();
    _postalCodeController.dispose();
    _industrialAreaController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _loadInitialProfile() async {
    final result = await _viewModel.loadProfile();
    if (!mounted || result.isFailure || result.data == null) {
      return;
    }
    final profile = result.data!;
    _companyNameController.text = profile.companyName;
    _nibController.text = profile.nib;
    _addressController.text = profile.companyAddress;
    _postalCodeController.text = profile.postalCode;
    _industrialAreaController.text = profile.industrialArea ?? '';
    setState(() {
      _selectedSector =
          profile.industrySector.trim().isEmpty ? null : profile.industrySector;
      _selectedEnvironmentalDoc =
          (profile.environmentalDoc ?? '').trim().isEmpty
              ? null
              : profile.environmentalDoc;
      _selectedProvince = (profile.province ?? '').trim().isEmpty
          ? null
          : profile.province;
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final docError =
        _viewModel.validateEnvironmentalDoc(_selectedEnvironmentalDoc);
    setState(() => _environmentalDocError = docError);
    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isFormValid || docError != null) {
      return;
    }

    final result = await _viewModel.saveProfile(
      companyName: _companyNameController.text,
      industrySector: _selectedSector ?? '',
      nib: _nibController.text,
      companyAddress: _addressController.text,
      postalCode: _postalCodeController.text,
      environmentalDoc: _selectedEnvironmentalDoc ?? '',
      province: _selectedProvince ?? '',
      industrialArea: _industrialAreaController.text,
    );

    if (!mounted) {
      return;
    }
    if (result.isFailure && !result.isUnauthorized) {
      AppSnackBar.showError(context, result.message);
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: const Text(
          'Perubahan yang belum disimpan akan hilang. Anda bisa melanjutkan pengisian profil saat masuk kembali.',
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lengkapi Profil Perusahaan')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            if (_viewModel.isLoading) {
              return const LoadingView(
                message: 'Memuat data awal perusahaan...',
              );
            }

            if (_viewModel.profile == null) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.pagePadding),
                child: EmptyState(
                  icon: Icons.cloud_off_rounded,
                  title: 'Gagal Memuat Profil',
                  message: _viewModel.errorMessage ??
                      'Data perusahaan belum bisa dimuat. Silakan coba lagi.',
                  actionLabel: 'Coba Lagi',
                  onAction: _loadInitialProfile,
                ),
              );
            }

            final companyName =
                widget.dependencies.sessionController.session?.companyName ??
                    _viewModel.profile!.companyName;

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.pagePadding),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.primarySoft,
                            borderRadius:
                                BorderRadius.circular(AppTheme.cardRadius),
                            border: Border.all(
                              color: AppTheme.primary.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                color: AppTheme.primary,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Selamat datang, $companyName',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Lengkapi dokumen lingkungan dan provinsi agar perhitungan emisi listrik sesuai dengan lokasi operasional perusahaan.',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppTheme.textSecondary,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        ProfileFormSections(
                          companyNameController: _companyNameController,
                          nibController: _nibController,
                          addressController: _addressController,
                          postalCodeController: _postalCodeController,
                          industrialAreaController: _industrialAreaController,
                          selectedSector: _selectedSector,
                          selectedEnvironmentalDoc: _selectedEnvironmentalDoc,
                          selectedProvince: _selectedProvince,
                          onSectorChanged: (value) {
                            setState(() => _selectedSector = value);
                            _viewModel.clearError();
                          },
                          onEnvironmentalDocChanged: (value) {
                            setState(() {
                              _selectedEnvironmentalDoc = value;
                              _environmentalDocError = null;
                            });
                            _viewModel.clearError();
                          },
                          onProvinceChanged: (value) {
                            setState(() => _selectedProvince = value);
                            _viewModel.clearError();
                          },
                          onFieldChanged: _viewModel.clearError,
                          viewModel: _viewModel,
                          enabled: !_viewModel.isSaving &&
                              !_viewModel.isLoggingOut,
                          errorMessage: _viewModel.errorMessage,
                          environmentalDocError: _environmentalDocError,
                        ),
                        const SizedBox(height: 18),
                        PrimaryButton(
                          label: 'Simpan & Masuk ke Dasbor',
                          isLoading: _viewModel.isSaving,
                          onPressed: _viewModel.isLoggingOut ? null : _submit,
                        ),
                        const SizedBox(height: 10),
                        PrimaryButton(
                          label: 'Keluar',
                          isOutlined: true,
                          color: AppTheme.danger,
                          isLoading: _viewModel.isLoggingOut,
                          onPressed:
                              _viewModel.isSaving ? null : _confirmLogout,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
