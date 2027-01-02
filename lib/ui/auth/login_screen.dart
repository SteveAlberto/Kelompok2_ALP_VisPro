import 'package:c_metric/app/app_config.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/ui/auth/auth_view_model.dart';
import 'package:c_metric/ui/auth/register_screen.dart';
import 'package:c_metric/ui/auth/widgets/auth_brand_header.dart';
import 'package:c_metric/ui/auth/widgets/auth_error_banner.dart';
import 'package:c_metric/ui/auth/widgets/demo_account_card.dart';
import 'package:c_metric/ui/shared/app_snack_bar.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  final Dependencies dependencies;

  const LoginScreen({
    super.key,
    required this.dependencies,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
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
    _emailController.dispose();
    _passwordController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration({
    required String hintText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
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
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    await _viewModel.login(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  Future<void> _loginWithDemo(String email, String password) async {
    FocusScope.of(context).unfocus();
    _emailController.text = email;
    _passwordController.text = password;
    await _viewModel.login(email: email, password: password);
  }

  Future<void> _openRegister() async {
    _viewModel.clearError();
    final registeredEmail = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => RegisterScreen(dependencies: widget.dependencies),
      ),
    );
    if (!mounted || registeredEmail == null || registeredEmail.isEmpty) {
      return;
    }
    _emailController.text = registeredEmail;
    _passwordController.clear();
    AppSnackBar.showSuccess(
      context,
      'Pendaftaran berhasil. Silakan masuk dengan kata sandimu.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: ListenableBuilder(
                listenable: _viewModel,
                builder: (context, _) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AuthBrandHeader(
                        title: 'C-Metric',
                        subtitle: '',
                        showTopBar: true,
                      ),
                      const SizedBox(height: 20),
                      Container(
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
                                title: 'Masuk ke C-Metric',
                                subtitle:
                                    'Hitung emisi karbon dan pantau perkembangan pelaporan perusahaan Anda',
                              ),
                              const SizedBox(height: 20),
                              if (_viewModel.errorMessage != null) ...[
                                AuthErrorBanner(
                                  message: _viewModel.errorMessage!,
                                ),
                                const SizedBox(height: 14),
                              ],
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
                                textInputAction: TextInputAction.done,
                                validator: _viewModel.validateLoginPassword,
                                onChanged: (_) => _viewModel.clearError(),
                                onFieldSubmitted: (_) => _submit(),
                                decoration: _fieldDecoration(
                                  hintText: 'Masukkan kata sandi',
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _viewModel.obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: const Color(0xFF44474F),
                                    ),
                                    onPressed:
                                        _viewModel.togglePasswordVisibility,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                height: 48,
                                child: ElevatedButton(
                                  onPressed:
                                      _viewModel.isLoading ? null : _submit,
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
                                          'Masuk',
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
                                      : _openRegister,
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    side: const BorderSide(
                                      color: Color(0xFFC2C6D4),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: const Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'Belum punya akun perusahaan? ',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w400,
                                            color: Color(0xFF44474F),
                                          ),
                                        ),
                                        TextSpan(
                                          text: 'Daftar Sekarang',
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
                      ),
                      if (AppConfig.useMock) ...[
                        const SizedBox(height: 16),
                        DemoAccountCard(
                          isLoading: _viewModel.isLoading,
                          onSelectAccount: _loginWithDemo,
                        ),
                      ],
                    ],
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
