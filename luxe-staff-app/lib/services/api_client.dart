import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/app_constants.dart';
import 'secure_storage_service.dart';

class ApiClient {
  String _baseUrl;
  final http.Client _httpClient;
  final Duration timeout;

  // Singleton pattern
  static ApiClient? _instance;

  factory ApiClient({
    http.Client? httpClient,
    String? baseUrl,
    Duration? timeout,
  }) {
    _instance ??= ApiClient._internal(
      httpClient: httpClient,
      baseUrl: baseUrl,
      timeout: timeout,
    );
    return _instance!;
  }

  ApiClient._internal({
    http.Client? httpClient,
    String? baseUrl,
    Duration? timeout,
  }) : _httpClient = httpClient ?? http.Client(),
       _baseUrl = baseUrl ?? AppConstants.apiBaseUrl,
       timeout = timeout ?? AppConstants.apiTimeout;

  // Get current baseUrl (support endpoint override)
  Future<String> get baseUrl async {
    // Check for endpoint override
    final storage = SecureStorageService();
    final override = await storage.getEndpointOverride();
    if (override != null && override.isNotEmpty) {
      return override.startsWith('http')
          ? '$override/api'
          : 'http://$override/api';
    }
    return _baseUrl;
  }

  // Update baseUrl manually (for testing)
  void setBaseUrl(String url) {
    _baseUrl = url;
  }

  Future<Uri> _uri(String path, [Map<String, String>? query]) async {
    final base = await baseUrl;
    return Uri.parse('$base$path').replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? query,
  }) async {
    try {
      final uri = await _uri(path, query);
      final res = await _httpClient.get(uri).timeout(timeout);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return json.decode(res.body) as Map<String, dynamic>;
      }
      throw Exception('GET $path failed: ${res.statusCode} ${res.body}');
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> postJson(String path, Object body) async {
    try {
      final uri = await _uri(path);
      final res = await _httpClient
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode(body),
          )
          .timeout(timeout);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return json.decode(res.body) as Map<String, dynamic>;
      }
      throw Exception('POST $path failed: ${res.statusCode} ${res.body}');
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> putJson(String path, Object body) async {
    try {
      final uri = await _uri(path);
      final res = await _httpClient
          .put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode(body),
          )
          .timeout(timeout);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return json.decode(res.body) as Map<String, dynamic>;
      }
      throw Exception('PUT $path failed: ${res.statusCode} ${res.body}');
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> patchJson(String path, Object body) async {
    try {
      final uri = await _uri(path);
      final res = await _httpClient
          .patch(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode(body),
          )
          .timeout(timeout);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return json.decode(res.body) as Map<String, dynamic>;
      }
      throw Exception('PATCH $path failed: ${res.statusCode} ${res.body}');
    } catch (e) {
      rethrow;
    }
  }

  Future<void> delete(String path) async {
    try {
      final uri = await _uri(path);
      final res = await _httpClient.delete(uri).timeout(timeout);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return;
      }
      throw Exception('DELETE $path failed: ${res.statusCode} ${res.body}');
    } catch (e) {
      rethrow;
    }
  }
}
