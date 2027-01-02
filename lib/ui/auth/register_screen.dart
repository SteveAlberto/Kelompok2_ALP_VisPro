import 'package:c_metric/dependencies.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/auth/auth_view_model.dart';
import 'package:c_metric/ui/auth/widgets/auth_brand_header.dart';
import 'package:c_metric/ui/auth/widgets/auth_error_banner.dart';
import 'package:c_metric/ui/auth/widgets/password_strength_checklist.dart';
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
  bool _acceptedTerms = false;
  String? _termsError;
  late final AuthViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = AuthViewModel(
      loginUseCase: widget.dependencies.loginUseCase,
      registerUseCase: widget.dependencies.registerUseCase,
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

  InputDecoration _fieldDecoration({
    required String hintText,
    String? helperText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      helperText: helperText,
      hintStyle: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFC2C6D4)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFC2C6D4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF004795), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFDC2626)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5),
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF191C20),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final termsMessage = _acceptedTerms
        ? null
        : 'Setujui Syarat & Ketentuan serta Kebijakan Privasi terlebih dulu.';
    setState(() => _termsError = termsMessage);

    if (!isFormValid || termsMessage != null) {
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
      backgroundColor: const Color(0xFFF8F9FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FF),
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Daftar Akun',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF191C20),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: ListenableBuilder(
                listenable: _viewModel,
                builder: (context, _) {
                  final password = _passwordController.text;
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFC2C6D4)),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const AuthBrandHeader(
                            showTopBar: false,
                            title: 'Daftar Akun Perusahaan',
                            subtitle:
                                'Mulai hitung dan pantau emisi jejak karbon perusahaan Anda',
                          ),
                          const SizedBox(height: 18),
                          if (_viewModel.errorMessage != null) ...[
                            AuthErrorBanner(message: _viewModel.errorMessage!),
                            const SizedBox(height: 14),
                          ],
                          _fieldLabel('Nama perusahaan'),
                          TextFormField(
                            controller: _companyNameController,
                            enabled: !_viewModel.isLoading,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            validator: _viewModel.validateCompanyName,
                            onChanged: (_) => _viewModel.clearError(),
                            decoration: _fieldDecoration(
                              hintText: 'PT Nusantara Energi Lestari',
                            ),
                          ),
                          const SizedBox(height: 14),
                          _fieldLabel('Sektor industri'),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedSector,
                            isExpanded: true,
                            validator: _viewModel.validateIndustrySector,
                            decoration: _fieldDecoration(
                              hintText: 'Pilih sektor industri',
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
                                    setState(() => _selectedSector = value);
                                    _viewModel.clearError();
                                  },
                          ),
                          const SizedBox(height: 14),
                          _fieldLabel('NIB'),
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
                            decoration: _fieldDecoration(
                              hintText: '13 digit Nomor Induk Berusaha',
                            ),
                          ),
                          const SizedBox(height: 14),
                          _fieldLabel('Alamat perusahaan'),
                          TextFormField(
                            controller: _addressController,
                            enabled: !_viewModel.isLoading,
                            maxLines: 2,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.next,
                            validator: _viewModel.validateCompanyAddress,
                            onChanged: (_) => _viewModel.clearError(),
                            decoration: _fieldDecoration(
                              hintText:
                                  'Jl. Jenderal Sudirman Kav. 52-53, Jakarta Selatan',
                            ),
                          ),
                          const SizedBox(height: 14),
                          _fieldLabel('Kode pos'),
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
                            decoration: _fieldDecoration(
                              hintText: '12190',
                              helperText: 'Tepat 5 digit angka',
                            ),
                          ),
                          const SizedBox(height: 14),
                          _fieldLabel('Email perusahaan'),
                          TextFormField(
                            controller: _emailController,
                            enabled: !_viewModel.isLoading,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autocorrect: false,
                            validator: _viewModel.validateEmail,
                            onChanged: (_) => _viewModel.clearError(),
                            decoration: _fieldDecoration(
                              hintText: 'keberlanjutan@perusahaan.co.id',
                            ),
                          ),
                          const SizedBox(height: 14),
                          _fieldLabel('Kata sandi'),
                          TextFormField(
                            controller: _passwordController,
                            enabled: !_viewModel.isLoading,
                            obscureText: _viewModel.obscurePassword,
                            textInputAction: TextInputAction.next,
                            validator: _viewModel.validateRegisterPassword,
                            onChanged: (_) {
                              _viewModel.clearError();
                              setState(() {});
                            },
                            decoration: _fieldDecoration(
                              hintText: 'Minimal 8 karakter',
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _viewModel.obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: const Color(0xFF44474F),
                                ),
                                onPressed: _viewModel.togglePasswordVisibility,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          PasswordStrengthChecklist(
                            hasMinLength: _viewModel.hasMinLength(password),
                            hasUppercase: _viewModel.hasUppercase(password),
                            hasNumber: _viewModel.hasNumber(password),
                          ),
                          const SizedBox(height: 14),
                          _fieldLabel('Konfirmasi sandi'),
                          TextFormField(
                            controller: _confirmPasswordController,
                            enabled: !_viewModel.isLoading,
                            obscureText: _viewModel.obscureConfirmPassword,
                            textInputAction: TextInputAction.done,
                            validator: (value) =>
                                _viewModel.validatePasswordConfirm(
                              value,
                              _passwordController.text,
                            ),
                            onChanged: (_) => _viewModel.clearError(),
                            onFieldSubmitted: (_) => _submit(),
                            decoration: _fieldDecoration(
                              hintText: 'Ulangi kata sandi',
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _viewModel.obscureConfirmPassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: const Color(0xFF44474F),
                                ),
                                onPressed:
                                    _viewModel.toggleConfirmPasswordVisibility,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: _viewModel.isLoading
                                ? null
                                : () {
                                    setState(() {
                                      _acceptedTerms = !_acceptedTerms;
                                      if (_acceptedTerms) {
                                        _termsError = null;
                                      }
                                    });
                                  },
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: Checkbox(
                                      value: _acceptedTerms,
                                      activeColor: const Color(0xFF004795),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      side: const BorderSide(
                                        color: Color(0xFFC2C6D4),
                                      ),
                                      onChanged: _viewModel.isLoading
                                          ? null
                                          : (value) {
                                              setState(() {
                                                _acceptedTerms = value ?? false;
                                                if (_acceptedTerms) {
                                                  _termsError = null;
                                                }
                                              });
                                            },
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Expanded(
                                    child: Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text: 'Saya menyetujui ',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Color(0xFF44474F),
                                            ),
                                          ),
                                          TextSpan(
                                            text: 'Syarat & Ketentuan',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF191C20),
                                              decoration:
                                                  TextDecoration.underline,
                                            ),
                                          ),
                                          TextSpan(
                                            text: ' serta ',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Color(0xFF44474F),
                                            ),
                                          ),
                                          TextSpan(
                                            text: 'Kebijakan Privasi',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF191C20),
                                              decoration:
                                                  TextDecoration.underline,
                                            ),
                                          ),
                                          TextSpan(
                                            text: ' C-Metric.',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Color(0xFF44474F),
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
                          if (_termsError != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              _termsError!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFDC2626),
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _viewModel.isLoading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF004795),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: _viewModel.isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          Colors.white,
                                        ),
                                      ),
                                    )
                                  : const Text(
                                      'Daftar Akun',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 48,
                            child: OutlinedButton(
                              onPressed: _viewModel.isLoading
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                side:
                                    const BorderSide(color: Color(0xFFC2C6D4)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Sudah memiliki akun? ',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w400,
                                        color: Color(0xFF44474F),
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'Masuk di sini',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF004795),
                                      ),
                                    ),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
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
