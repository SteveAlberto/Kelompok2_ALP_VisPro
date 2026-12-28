import 'package:c_metric/app/app_config.dart';
import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/data/repositories/mock_data_store.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/ui/auth/register_screen.dart';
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
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = true;
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitLogin({String? email, String? password}) async {
    final targetEmail = email ?? _emailController.text.trim();
    final targetPassword = password ?? _passwordController.text;
    setState(() => _isLoading = true);

    final result = await widget.dependencies.authRepository.login(
      email: targetEmail,
      password: targetPassword,
      rememberMe: _rememberMe,
    );

    if (!mounted) {
      return;
    }
    setState(() => _isLoading = false);

    if (result.isFailure || result.data == null) {
      AppSnackBar.showError(context, result.message);
      return;
    }

    widget.dependencies.sessionController.onLoggedIn(result.data!);
  }

  Future<void> _openRegister() async {
    final registeredEmail = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => RegisterScreen(dependencies: widget.dependencies),
      ),
    );
    if (!mounted || registeredEmail == null || registeredEmail.isEmpty) {
      return;
    }
    _emailController.text = registeredEmail;
    AppSnackBar.showSuccess(
      context,
      'Akun berhasil dibuat. Silakan masuk dengan kata sandimu.',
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
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppTheme.primarySoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.eco_rounded,
                      color: AppTheme.primary,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Masuk ke C-Metric',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Pantau dan hitung emisi karbon perusahaan Anda dengan lebih mudah.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Email Perusahaan',
                              hintText: 'nama@perusahaan.co.id',
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              labelText: 'Kata Sandi',
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          CheckboxListTile(
                            value: _rememberMe,
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: const Text(
                              'Ingat Saya selama 7 hari',
                              style: TextStyle(fontSize: 14),
                            ),
                            onChanged: (value) {
                              setState(() => _rememberMe = value ?? false);
                            },
                          ),
                          const SizedBox(height: 8),
                          PrimaryButton(
                            label: 'Masuk',
                            isLoading: _isLoading,
                            onPressed: _submitLogin,
                          ),
                          const SizedBox(height: 10),
                          PrimaryButton(
                            label: 'Daftar Akun Perusahaan',
                            isOutlined: true,
                            onPressed: _isLoading ? null : _openRegister,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (AppConfig.useMock) ...[
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Akses Cepat Akun Contoh',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            PrimaryButton(
                              label: 'PT Nusantara Kimia (Data Lengkap)',
                              isOutlined: true,
                              onPressed: _isLoading
                                  ? null
                                  : () => _submitLogin(
                                        email: MockDataStore.demoCompleteEmail,
                                        password: 'Nusantara2026',
                                      ),
                            ),
                            const SizedBox(height: 8),
                            PrimaryButton(
                              label: 'PT Sinar Baja (Akun Baru)',
                              isOutlined: true,
                              onPressed: _isLoading
                                  ? null
                                  : () => _submitLogin(
                                        email: MockDataStore.demoNewEmail,
                                        password: 'SinarBaja2026',
                                      ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
