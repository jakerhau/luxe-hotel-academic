import 'package:ho_su_connect/services/api_client.dart';

class CardService {
  final ApiClient _apiClient = ApiClient();

  /// Get card by card code
  /// Returns null if card not found (404)
  Future<Map<String, dynamic>?> getCardByCode(
    int hotelId,
    String cardCode,
  ) async {
    try {
      final response = await _apiClient.getJson(
        '/pms/cards/by-code?hotelId=$hotelId&cardCode=$cardCode',
      );

      if (response['code'] == 404) {
        return null;
      }

      return response['result'] as Map<String, dynamic>?;
    } catch (e) {
      // If 404 or not found, return null
      return null;
    }
  }

  /// Setup new card with card_code and entry_code
  Future<Map<String, dynamic>> setupCard({
    required int hotelId,
    required String cardCode,
    required String entryCode,
  }) async {
    final response = await _apiClient.postJson('/pms/cards/setup', {
      'hotelId': hotelId,
      'cardCode': cardCode,
      'entryCode': entryCode,
    });
    return response['result'] as Map<String, dynamic>;
  }

  /// Update entry code for existing card
  Future<Map<String, dynamic>> updateCardEntryCode({
    required int cardId,
    required String entryCode,
  }) async {
    final response = await _apiClient.patchJson(
      '/pms/cards/$cardId/entry-code',
      {'entryCode': entryCode},
    );
    return response['result'] as Map<String, dynamic>;
  }

  /// Revoke (vô hiệu hóa) một card
  Future<Map<String, dynamic>> revokeCard(int cardId) async {
    final response = await _apiClient.postJson('/pms/cards/$cardId/revoke', {});
    return response['result'] as Map<String, dynamic>;
  }

  /// Get all cards by entry code (for room info display)
  Future<List<Map<String, dynamic>>> getCardsByEntryCode({
    required int hotelId,
    required String entryCode,
  }) async {
    final response = await _apiClient.getJson(
      '/pms/cards/by-entry-code?hotelId=$hotelId&entryCode=$entryCode',
    );
    final List<dynamic> data = response['result'] as List<dynamic>;
    return data.map((e) => e as Map<String, dynamic>).toList();
  }
}
