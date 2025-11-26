import 'api_client.dart';

class BookingService {
  final ApiClient _apiClient = ApiClient();

  // ==========================================
  // GET BOOKINGS
  // ==========================================

  /// GET /api/public/bookings/by-room/{roomNumber}
  Future<Map<String, dynamic>> getActiveBookingByRoomNumber(
    String roomNumber,
  ) async {
    final response = await _apiClient.getJson(
      '/public/bookings/by-room/$roomNumber',
    );
    return response['result'] as Map<String, dynamic>;
  }

  /// GET /api/public/bookings/by-card/{cardCode}
  Future<Map<String, dynamic>> getActiveBookingByCardCode(
    String cardCode,
  ) async {
    final response = await _apiClient.getJson(
      '/public/bookings/by-card/$cardCode',
    );
    return response['result'] as Map<String, dynamic>;
  }
}
