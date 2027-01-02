import 'package:c_metric/dependencies.dart';
import 'package:c_metric/domain/models/company_profile.dart';
import 'package:c_metric/ui/profile/profile_view_model.dart';
import 'package:c_metric/ui/profile/widgets/profile_form_sections.dart';
import 'package:c_metric/ui/profile/widgets/profile_header_card.dart';
import 'package:c_metric/ui/shared/app_snack_bar.dart';
import 'package:flutter/material.dart';

class ProfileEditScreen extends StatefulWidget {
  final Dependencies dependencies;
  final CompanyProfile initialProfile;

  const ProfileEditScreen({
    super.key,
    required this.dependencies,
    required this.initialProfile,
  });

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _companyNameController;
  late final TextEditingController _nibController;
  late final TextEditingController _addressController;
  late final TextEditingController _postalCodeController;
  late final TextEditingController _industrialAreaController;
  late final ProfileViewModel _viewModel;

  String? _selectedSector;
  String? _selectedEnvironmentalDoc;
  String? _selectedProvince;
  String? _environmentalDocError;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialProfile;
    _companyNameController = TextEditingController(text: initial.companyName);
    _nibController = TextEditingController(text: initial.nib);
    _addressController = TextEditingController(text: initial.companyAddress);
    _postalCodeController = TextEditingController(text: initial.postalCode);
    _industrialAreaController =
        TextEditingController(text: initial.industrialArea ?? '');
    _selectedSector =
        initial.industrySector.trim().isEmpty ? null : initial.industrySector;
    _selectedEnvironmentalDoc =
        (initial.environmentalDoc ?? '').trim().isEmpty
            ? null
            : initial.environmentalDoc;
    _selectedProvince =
        (initial.province ?? '').trim().isEmpty ? null : initial.province;

    _viewModel = ProfileViewModel(
      getProfileUseCase: widget.dependencies.getProfileUseCase,
      saveProfileUseCase: widget.dependencies.saveProfileUseCase,
      logoutUseCase: widget.dependencies.logoutUseCase,
      sessionController: widget.dependencies.sessionController,
    );
    _viewModel.seedProfile(initial);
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
    if (result.isUnauthorized) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    if (result.isFailure) {
      AppSnackBar.showError(context, result.message);
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FF),
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Edit Profil Perusahaan',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Color(0xFF00561C),
          ),
        ),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Form(
                    key: _formKey,
                    child: Container(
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
                            ProfileHeaderCard(profile: widget.initialProfile),
                            Padding(
                              padding: const EdgeInsets.all(18),
                              child: ProfileFormSections(
                                companyNameController: _companyNameController,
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
                                enabled: !_viewModel.isSaving,
                                errorMessage: _viewModel.errorMessage,
                                environmentalDocError: _environmentalDocError,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(16),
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
                                    height: 48,
                                    child: ElevatedButton(
                                      onPressed:
                                          _viewModel.isSaving ? null : _submit,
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
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.2,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                        Color>(
                                                  Colors.white,
                                                ),
                                              ),
                                            )
                                          : const Text(
                                              'Simpan Perubahan',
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
