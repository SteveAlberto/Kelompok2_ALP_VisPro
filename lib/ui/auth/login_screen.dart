import 'package:c_metric/app/app_config.dart';
import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/ui/auth/auth_view_model.dart';
import 'package:c_metric/ui/auth/register_screen.dart';
import 'package:c_metric/ui/auth/widgets/auth_brand_header.dart';
import 'package:c_metric/ui/auth/widgets/auth_error_banner.dart';
import 'package:c_metric/ui/auth/widgets/demo_account_card.dart';
import 'package:c_metric/ui/shared/app_snack_bar.dart';
import 'package:c_metric/ui/shared/primary_button.dart';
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
      authRepository: widget.dependencies.authRepository,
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
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.pagePadding),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: ListenableBuilder(
                listenable: _viewModel,
                builder: (context, _) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AuthBrandHeader(
                        title: 'Masuk ke C-Metric',
                        subtitle:
                            'Pantau dan hitung emisi karbon perusahaan Anda dengan lebih mudah.',
                      ),
                      const SizedBox(height: 24),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (_viewModel.errorMessage != null) ...[
                                  AuthErrorBanner(
                                    message: _viewModel.errorMessage!,
                                  ),
                                  const SizedBox(height: 14),
                                ],
                                TextFormField(
                                  controller: _emailController,
                                  enabled: !_viewModel.isLoading,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  autocorrect: false,
                                  validator: _viewModel.validateEmail,
                                  onChanged: (_) => _viewModel.clearError(),
                                  decoration: const InputDecoration(
                                    labelText: 'Email Perusahaan',
                                    hintText: 'nama@perusahaan.co.id',
                                    prefixIcon: Icon(Icons.mail_outline_rounded),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _passwordController,
                                  enabled: !_viewModel.isLoading,
                                  obscureText: _viewModel.obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  validator: _viewModel.validateLoginPassword,
                                  onChanged: (_) => _viewModel.clearError(),
                                  onFieldSubmitted: (_) => _submit(),
                                  decoration: InputDecoration(
                                    labelText: 'Kata Sandi',
                                    prefixIcon: const Icon(
                                      Icons.lock_outline_rounded,
                                    ),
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
                                const SizedBox(height: 16),
                                PrimaryButton(
                                  label: 'Masuk',
                                  isLoading: _viewModel.isLoading,
                                  onPressed: _submit,
                                ),
                                const SizedBox(height: 10),
                                PrimaryButton(
                                  label: 'Daftar Akun Perusahaan',
                                  isOutlined: true,
                                  onPressed:
                                      _viewModel.isLoading ? null : _openRegister,
                                ),
                              ],
                            ),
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
