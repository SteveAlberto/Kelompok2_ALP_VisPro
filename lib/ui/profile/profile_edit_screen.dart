import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/domain/models/company_profile.dart';
import 'package:c_metric/ui/profile/profile_view_model.dart';
import 'package:c_metric/ui/profile/widgets/profile_form_sections.dart';
import 'package:c_metric/ui/shared/app_snack_bar.dart';
import 'package:c_metric/ui/shared/primary_button.dart';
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
      profileRepository: widget.dependencies.profileRepository,
      authRepository: widget.dependencies.authRepository,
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
      appBar: AppBar(title: const Text('Edit Profil Perusahaan')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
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
                          enabled: !_viewModel.isSaving,
                          errorMessage: _viewModel.errorMessage,
                          environmentalDocError: _environmentalDocError,
                        ),
                        const SizedBox(height: 18),
                        PrimaryButton(
                          label: 'Simpan Perubahan',
                          isLoading: _viewModel.isSaving,
                          onPressed: _submit,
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
