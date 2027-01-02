import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/ui/profile/profile_view_model.dart';
import 'package:c_metric/ui/profile/widgets/profile_form_sections.dart';
import 'package:c_metric/ui/profile/widgets/profile_header_card.dart';
import 'package:c_metric/ui/shared/app_snack_bar.dart';
import 'package:c_metric/ui/shared/empty_state.dart';
import 'package:c_metric/ui/shared/loading_view.dart';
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
      getProfileUseCase: widget.dependencies.getProfileUseCase,
      saveProfileUseCase: widget.dependencies.saveProfileUseCase,
      logoutUseCase: widget.dependencies.logoutUseCase,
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
      backgroundColor: const Color(0xFFF8F9FF),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            if (_viewModel.isLoading) {
              return const LoadingView(
                message: 'Memuat data awal perusahaan...',
              );
            }

            final profile = _viewModel.profile;
            if (profile == null) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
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

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Lengkapi Profil Perusahaan',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF00561C),
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Lengkapi dokumen lingkungan dan provinsi agar perhitungan emisi listrik sesuai dengan lokasi operasional perusahaan.',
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
                                  child: ProfileFormSections(
                                    companyNameController:
                                        _companyNameController,
                                    nibController: _nibController,
                                    addressController: _addressController,
                                    postalCodeController: _postalCodeController,
                                    industrialAreaController:
                                        _industrialAreaController,
                                    selectedSector: _selectedSector,
                                    selectedEnvironmentalDoc:
                                        _selectedEnvironmentalDoc,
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
                                    environmentalDocError:
                                        _environmentalDocError,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFEFF4FF),
                                    border: Border(
                                      top: BorderSide(
                                        color: Color(0xFFC2C6D4),
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      SizedBox(
                                        height: 48,
                                        child: ElevatedButton(
                                          onPressed: _viewModel.isSaving ||
                                                  _viewModel.isLoggingOut
                                              ? null
                                              : _submit,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xFF004795),
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                          child: _viewModel.isSaving
                                              ? const SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child:
                                                      CircularProgressIndicator(
                                                    strokeWidth: 2.2,
                                                    valueColor:
                                                        AlwaysStoppedAnimation<
                                                            Color>(
                                                      Colors.white,
                                                    ),
                                                  ),
                                                )
                                              : const Text(
                                                  'Simpan & Masuk ke Dasbor',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      SizedBox(
                                        height: 44,
                                        child: OutlinedButton(
                                          onPressed: _viewModel.isSaving ||
                                                  _viewModel.isLoggingOut
                                              ? null
                                              : _confirmLogout,
                                          style: OutlinedButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            foregroundColor: AppTheme.danger,
                                            side: const BorderSide(
                                              color: AppTheme.danger,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                          child: const Text(
                                            'Keluar',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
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
