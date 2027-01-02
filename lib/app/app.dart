import 'package:c_metric/app/app_config.dart';
import 'package:c_metric/app/app_shell.dart';
import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/data/repositories/auth_repository.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/domain/models/auth_session.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/auth/login_screen.dart';
import 'package:c_metric/ui/profile/profile_setup_screen.dart';
import 'package:c_metric/ui/shared/app_snack_bar.dart';
import 'package:c_metric/ui/shared/loading_view.dart';
import 'package:flutter/material.dart';

class SessionController extends ChangeNotifier {
  final AuthRepository authRepository;

  bool _isChecking = true;
  AuthSession? _session;
  String? _noticeMessage;

  SessionController({required this.authRepository});

  bool get isChecking => _isChecking;
  AuthSession? get session => _session;
  String? get noticeMessage => _noticeMessage;

  Future<void> initialize() async {
    _isChecking = true;
    notifyListeners();
    _session = await authRepository.getSavedSession();
    _isChecking = false;
    notifyListeners();
  }

  void onLoggedIn(AuthSession session) {
    _session = session;
    _noticeMessage = null;
    notifyListeners();
  }

  void onProfileCompleted({String? companyName}) {
    final current = _session;
    if (current == null) {
      return;
    }
    _session = current.copyWith(
      profileCompleted: true,
      companyName: companyName != null && companyName.isNotEmpty
          ? companyName
          : current.companyName,
    );
    notifyListeners();
  }

  void onLoggedOut() {
    _session = null;
    _noticeMessage = null;
    notifyListeners();
  }

  Future<void> logout() async {
    await authRepository.logout();
    onLoggedOut();
  }

  Future<void> handleUnauthorized() async {
    await authRepository.logout();
    _session = null;
    _noticeMessage = AppMessages.sessionExpired;
    notifyListeners();
  }

  void consumeNotice() {
    _noticeMessage = null;
  }
}

class CMetricApp extends StatefulWidget {
  final Dependencies dependencies;

  const CMetricApp({
    super.key,
    required this.dependencies,
  });

  @override
  State<CMetricApp> createState() => _CMetricAppState();
}

class _CMetricAppState extends State<CMetricApp> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    widget.dependencies.sessionController.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      scaffoldMessengerKey: _messengerKey,
      home: ListenableBuilder(
        listenable: widget.dependencies.sessionController,
        builder: (context, _) {
          final controller = widget.dependencies.sessionController;

          final notice = controller.noticeMessage;
          if (notice != null && notice.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) {
                return;
              }
              final messengerContext = _messengerKey.currentContext;
              if (messengerContext != null) {
                AppSnackBar.showError(messengerContext, notice);
              }
              controller.consumeNotice();
            });
          }

          if (controller.isChecking) {
            return const Scaffold(
              body: LoadingView(message: 'Menyiapkan C-Metric...'),
            );
          }

          final session = controller.session;
          if (session == null) {
            return LoginScreen(dependencies: widget.dependencies);
          }

          if (!session.profileCompleted) {
            return ProfileSetupScreen(dependencies: widget.dependencies);
          }

          return AppShell(dependencies: widget.dependencies);
        },
      ),
    );
  }
}
