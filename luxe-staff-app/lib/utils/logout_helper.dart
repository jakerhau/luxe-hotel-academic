import 'package:flutter/material.dart';
import '../services/secure_storage_service.dart';
import '../screens/role_selection_screen.dart';

/// Helper function for logout that clears auto-login and navigates to login screen
Future<void> performLogout(BuildContext context) async {
  // Clear auto-login to prevent automatic re-login
  await SecureStorageService().clearAutoLogin();

  if (context.mounted) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const RoleSelectionScreen()),
      (route) => false, // Remove all previous routes
    );
  }
}
