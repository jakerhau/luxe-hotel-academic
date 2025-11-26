import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  // Keys
  static const String _keyEmail = 'user_email';
  static const String _keyRole = 'user_role';
  static const String _keyPassword = 'user_password';
  static const String _keyToken = 'auth_token';
  static const String _keyPort = 'user_port';
  static const String _keyIsSupportDevice = 'is_support_device';
  static const String _keyRememberMe = 'remember_me';
  static const String _keyEndpointOverride = 'endpoint_override';

  // Save login credentials
  Future<void> saveCredentials({
    required String email,
    required String role,
    String? password,
    bool isSupportDevice = false,
    bool rememberMe = false,
  }) async {
    await _storage.write(key: _keyEmail, value: email);
    await _storage.write(key: _keyRole, value: role);
    await _storage.write(
      key: _keyIsSupportDevice,
      value: isSupportDevice.toString(),
    );
    await _storage.write(key: _keyRememberMe, value: rememberMe.toString());

    // Only save password for support devices
    if (isSupportDevice && password != null) {
      await _storage.write(key: _keyPassword, value: password);
    } else {
      await _storage.delete(key: _keyPassword);
    }
  }

  // Save auth token
  Future<void> saveToken(String token) async {
    await _storage.write(key: _keyToken, value: token);
  }

  // Save port
  Future<void> savePort(int? port) async {
    if (port != null) {
      await _storage.write(key: _keyPort, value: port.toString());
    } else {
      await _storage.delete(key: _keyPort);
    }
  }

  // Get credentials
  Future<Map<String, String?>> getCredentials() async {
    return {
      'email': await _storage.read(key: _keyEmail),
      'role': await _storage.read(key: _keyRole),
      'password': await _storage.read(key: _keyPassword),
      'isSupportDevice': await _storage.read(key: _keyIsSupportDevice),
      'rememberMe': await _storage.read(key: _keyRememberMe),
    };
  }

  // Get token
  Future<String?> getToken() async {
    return await _storage.read(key: _keyToken);
  }

  // Get port
  Future<int?> getPort() async {
    final portStr = await _storage.read(key: _keyPort);
    return portStr != null ? int.tryParse(portStr) : null;
  }

  // Check if should auto-login (support device with saved password)
  Future<bool> shouldAutoLogin() async {
    final creds = await getCredentials();
    final isSupportDevice = creds['isSupportDevice'] == 'true';
    final hasPassword = creds['password'] != null;
    final hasEmail = creds['email'] != null;
    return isSupportDevice && hasPassword && hasEmail;
  }

  // Clear all data
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  // Clear password only (for logout but keep email/role)
  Future<void> clearPassword() async {
    await _storage.delete(key: _keyPassword);
    await _storage.delete(key: _keyToken);
  }

  // Clear auto-login flags (when user manually logs out)
  Future<void> clearAutoLogin() async {
    await _storage.delete(key: _keyPassword);
    await _storage.delete(key: _keyToken);
    await _storage.delete(key: _keyIsSupportDevice);
    await _storage.delete(key: _keyEmail); // Also clear email
    await _storage.delete(key: _keyRole); // Also clear role
  }

  // Endpoint override management
  Future<void> saveEndpointOverride(String endpoint) async {
    await _storage.write(key: _keyEndpointOverride, value: endpoint);
  }

  Future<String?> getEndpointOverride() async {
    return await _storage.read(key: _keyEndpointOverride);
  }

  Future<void> clearEndpointOverride() async {
    await _storage.delete(key: _keyEndpointOverride);
  }
}
