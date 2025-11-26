import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ho_su_connect/screens/role_selection_screen.dart';
import 'package:ho_su_connect/services/auth_service.dart';
import 'package:ho_su_connect/services/secure_storage_service.dart';

void main() {
  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Luxe Staff App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.light,
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.blue,
            side: const BorderSide(color: Colors.blue),
          ),
        ),
      ),
      home: const AppStartup(),
    );
  }
}

class AppStartup extends StatefulWidget {
  const AppStartup({super.key});

  @override
  State<AppStartup> createState() => _AppStartupState();
}

class _AppStartupState extends State<AppStartup> {
  final AuthService _authService = AuthService();
  final SecureStorageService _storage = SecureStorageService();
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkAutoLogin();
  }

  Future<void> _checkAutoLogin() async {
    try {
      final shouldAuto = await _storage.shouldAutoLogin();

      if (shouldAuto) {
        // Try auto-login for support device
        final authResponse = await _authService.autoLogin();

        if (mounted && authResponse != null) {
          // Navigate to role selection with auto-login flag
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => RoleSelectionScreen(
                currentUser: authResponse.user,
                fromAutoLogin: true,
              ),
            ),
          );
          return;
        }
      }
    } catch (e) {
      // Auto-login failed, show normal login screen
      debugPrint('Auto-login failed: $e');
    }

    // Show normal login screen
    if (mounted) {
      setState(() => _isChecking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Đang kiểm tra đăng nhập tự động...'),
            ],
          ),
        ),
      );
    }

    return const RoleSelectionScreen();
  }
}
