import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/auth/auth_view_model.dart';
import 'package:c_metric/ui/auth/widgets/auth_brand_header.dart';
import 'package:c_metric/ui/auth/widgets/auth_error_banner.dart';
import 'package:c_metric/ui/auth/widgets/password_strength_checklist.dart';
import 'package:c_metric/ui/shared/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RegisterScreen extends StatefulWidget {
  final Dependencies dependencies;

  const RegisterScreen({
    super.key,
    required this.dependencies,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyNameController = TextEditingController();
  final _nibController = TextEditingController();
  final _addressController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String? _selectedSector;
  late final AuthViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = AuthViewModel(
      authRepository: widget.dependencies.authRepository,
      sessionController: widget.dependencies.sessionController,
    );
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _nibController.dispose();
    _addressController.dispose();
    _postalCodeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final result = await _viewModel.register(
      companyName: _companyNameController.text,
      industrySector: _selectedSector ?? '',
      nib: _nibController.text,
      companyAddress: _addressController.text,
      postalCode: _postalCodeController.text,
      email: _emailController.text,
      password: _passwordController.text,
      passwordConfirm: _confirmPasswordController.text,
    );

    if (!mounted) {
      return;
    }

    if (result.isSuccess) {
      Navigator.of(context).pop(_emailController.text.trim().toLowerCase());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun Perusahaan')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.pagePadding),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: ListenableBuilder(
                listenable: _viewModel,
                builder: (context, _) {
                  final password = _passwordController.text;
                  return Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const AuthBrandHeader(
                          showBadge: false,
                          title: 'Buat Akun Perusahaan',
                          subtitle:
                              'Lengkapi identitas perusahaan untuk mulai mencatat emisi karbon.',
                        ),
                        const SizedBox(height: 16),
                        if (_viewModel.errorMessage != null) ...[
                          AuthErrorBanner(message: _viewModel.errorMessage!),
                          const SizedBox(height: 14),
                        ],
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Identitas Perusahaan',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _companyNameController,
                                  enabled: !_viewModel.isLoading,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  validator: _viewModel.validateCompanyName,
                                  onChanged: (_) => _viewModel.clearError(),
                                  decoration: const InputDecoration(
                                    labelText: 'Nama Perusahaan',
                                    hintText: 'Contoh: PT Maju Lestari',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<String>(
                                  initialValue: _selectedSector,
                                  isExpanded: true,
                                  validator: _viewModel.validateIndustrySector,
                                  decoration: const InputDecoration(
                                    labelText: 'Sektor Industri',
                                  ),
                                  items: AppMessages.industrySectors
                                      .map(
                                        (sector) => DropdownMenuItem<String>(
                                          value: sector,
                                          child: Text(
                                            sector,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: _viewModel.isLoading
                                      ? null
                                      : (value) {
                                          setState(
                                            () => _selectedSector = value,
                                          );
                                          _viewModel.clearError();
                                        },
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _nibController,
                                  enabled: !_viewModel.isLoading,
                                  keyboardType: TextInputType.number,
                                  textInputAction: TextInputAction.next,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(13),
                                  ],
                                  validator: _viewModel.validateNib,
                                  onChanged: (_) => _viewModel.clearError(),
                                  decoration: const InputDecoration(
                                    labelText: 'Nomor Induk Berusaha (NIB)',
                                    helperText: 'Tepat 13 digit angka',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _addressController,
                                  enabled: !_viewModel.isLoading,
                                  maxLines: 2,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  textInputAction: TextInputAction.next,
                                  validator: _viewModel.validateCompanyAddress,
                                  onChanged: (_) => _viewModel.clearError(),
                                  decoration: const InputDecoration(
                                    labelText: 'Alamat Lengkap Perusahaan',
                                    hintText:
                                        'Jalan, kelurahan/kecamatan, kota/kabupaten',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _postalCodeController,
                                  enabled: !_viewModel.isLoading,
                                  keyboardType: TextInputType.number,
                                  textInputAction: TextInputAction.next,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(5),
                                  ],
                                  validator: _viewModel.validatePostalCode,
                                  onChanged: (_) => _viewModel.clearError(),
                                  decoration: const InputDecoration(
                                    labelText: 'Kode Pos',
                                    helperText: 'Tepat 5 digit angka',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Akun Masuk',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _emailController,
                                  enabled: !_viewModel.isLoading,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  autocorrect: false,
                                  validator: _viewModel.validateEmail,
                                  onChanged: (_) => _viewModel.clearError(),
                                  decoration: const InputDecoration(
                                    labelText: 'Email Resmi Perusahaan',
                                    hintText: 'nama@perusahaan.co.id',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _passwordController,
                                  enabled: !_viewModel.isLoading,
                                  obscureText: _viewModel.obscurePassword,
                                  textInputAction: TextInputAction.next,
                                  validator:
                                      _viewModel.validateRegisterPassword,
                                  onChanged: (_) {
                                    _viewModel.clearError();
                                    setState(() {});
                                  },
                                  decoration: InputDecoration(
                                    labelText: 'Kata Sandi',
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _viewModel.obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                      onPressed:
                                          _viewModel.togglePasswordVisibility,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                PasswordStrengthChecklist(
                                  hasMinLength:
                                      _viewModel.hasMinLength(password),
                                  hasUppercase:
                                      _viewModel.hasUppercase(password),
                                  hasNumber: _viewModel.hasNumber(password),
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _confirmPasswordController,
                                  enabled: !_viewModel.isLoading,
                                  obscureText:
                                      _viewModel.obscureConfirmPassword,
                                  textInputAction: TextInputAction.done,
                                  validator: (value) =>
                                      _viewModel.validatePasswordConfirm(
                                    value,
                                    _passwordController.text,
                                  ),
                                  onChanged: (_) => _viewModel.clearError(),
                                  onFieldSubmitted: (_) => _submit(),
                                  decoration: InputDecoration(
                                    labelText: 'Konfirmasi Kata Sandi',
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _viewModel.obscureConfirmPassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                      onPressed: _viewModel
                                          .toggleConfirmPasswordVisibility,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        PrimaryButton(
                          label: 'Daftar Sekarang',
                          isLoading: _viewModel.isLoading,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _viewModel.isLoading
                              ? null
                              : () => Navigator.of(context).pop(),
                          child: const Text('Sudah punya akun? Masuk'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
