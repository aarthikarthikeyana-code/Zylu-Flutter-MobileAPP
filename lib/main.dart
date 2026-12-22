import 'package:flutter/material.dart';
import 'core/theme/zylu_theme.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/splash_screen.dart';
import 'services/employee_api_service.dart';
import 'state/employee_store.dart';

void main() {
  runApp(const ZyluApp());
}

class ZyluApp extends StatefulWidget {
  const ZyluApp({super.key});

  @override
  State<ZyluApp> createState() => _ZyluAppState();
}

class _ZyluAppState extends State<ZyluApp> {
  late final EmployeeStore _store;
  bool _showSplash = true;
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _store = EmployeeStore(apiService: EmployeeApiService());
    _store.initialize();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget currentScreen;
    if (_showSplash) {
      currentScreen = SplashScreen(
        key: const ValueKey('splash'),
        onFinished: () => setState(() => _showSplash = false),
      );
    } else if (!_isAuthenticated) {
      currentScreen = LoginScreen(
        key: const ValueKey('login'),
        onAuthenticate: _store.login,
        onLoginSuccess: () => setState(() => _isAuthenticated = true),
      );
    } else {
      currentScreen = MainShell(
        key: const ValueKey('main'),
        store: _store,
        onLogout: () async {
          await _store.logout();
          if (!mounted) return;
          setState(() => _isAuthenticated = false);
        },
      );
    }

    return MaterialApp(
      title: 'Zylu Employee Management',
      debugShowCheckedModeBanner: false,
      theme: ZyluTheme.lightTheme,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: currentScreen,
      ),
    );
  }
}
