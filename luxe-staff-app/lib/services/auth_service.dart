import 'package:ho_su_connect/models/user.dart';
import 'package:ho_su_connect/services/api_client.dart';
import 'package:ho_su_connect/services/secure_storage_service.dart';

class AuthResponse {
  final String token;
  final DateTime expires;
  final int? port;
  final User user;

  AuthResponse({
    required this.token,
    required this.expires,
    this.port,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] as String,
      expires: DateTime.parse(json['expires'] as String),
      port: json['port'] as int?,
      user: User.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

class AuthService {
  final ApiClient _apiClient = ApiClient();
  final SecureStorageService _storage = SecureStorageService();

  /// Staff login
  Future<AuthResponse> staffLogin({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.postJson('/auth/staff/login', {
      'email': email,
      'password': password,
    });

    final authResponse = AuthResponse.fromJson(
      response['result'] as Map<String, dynamic>,
    );

    // Save token
    await _storage.saveToken(authResponse.token);

    // Save port if available
    if (authResponse.port != null) {
      await _storage.savePort(authResponse.port);
    }

    return authResponse;
  }

  /// Auto-login for support devices
  Future<AuthResponse?> autoLogin() async {
    final shouldAuto = await _storage.shouldAutoLogin();
    if (!shouldAuto) return null;

    final creds = await _storage.getCredentials();
    final email = creds['email'];
    final password = creds['password'];

    if (email == null || password == null) return null;

    try {
      return await staffLogin(email: email, password: password);
    } catch (e) {
      // Auto-login failed, clear password
      await _storage.clearPassword();
      return null;
    }
  }

  /// Get saved token
  Future<String?> getToken() async {
    return await _storage.getToken();
  }

  /// Get saved port
  Future<int?> getPort() async {
    return await _storage.getPort();
  }

  /// Logout
  Future<void> logout({bool clearAll = false}) async {
    if (clearAll) {
      await _storage.clearAll();
    } else {
      await _storage.clearPassword();
    }
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Change password
  Future<void> changePassword({
    required int userId,
    required String oldPassword,
    required String newPassword,
    required String confirmNewPassword,
  }) async {
    await _apiClient.postJson('/users/$userId/password/change', {
      'oldPassword': oldPassword,
      'newPassword': newPassword,
      'confirmNewPassword': confirmNewPassword,
    });
  }
}
