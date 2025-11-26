import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:luxe_guest_app/config/app_config.dart';
import 'package:luxe_guest_app/services/storage_service.dart';
import 'package:luxe_guest_app/screens/webview_screen.dart';

void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations (allow all)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Initialize app configuration
  try {
    await AppConfig.initialize();
    AppConfig().printConfig();
  } catch (e) {
    // ignore: avoid_print
    print('Error loading configuration: $e');
  }

  // Initialize storage service
  try {
    await StorageService().initialize();
  } catch (e) {
    // ignore: avoid_print
    print('Error initializing storage: $e');
  }

  // Run the app
  runApp(const LuxeGuestApp());
}

class LuxeGuestApp extends StatelessWidget {
  const LuxeGuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    final config = AppConfig();

    return MaterialApp(
      title: config.appName,
      debugShowCheckedModeBanner: config.isDevelopment,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1976D2),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1976D2),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const WebViewScreen(),
    );
  }
}
