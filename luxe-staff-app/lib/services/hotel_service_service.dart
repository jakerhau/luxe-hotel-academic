import 'api_client.dart';

class HotelServiceService {
  final ApiClient _apiClient = ApiClient();

  // ==========================================
  // GET HOTEL SERVICES
  // ==========================================

  /// GET /hotel-services?hotelId={hotelId}
  Future<List<Map<String, dynamic>>> getServicesByHotel(int hotelId) async {
    final response = await _apiClient.getJson(
      '/hotel-services?hotelId=$hotelId',
    );
    return List<Map<String, dynamic>>.from(response['result'] ?? []);
  }

  /// GET /hotel-services/{id}
  Future<Map<String, dynamic>> getServiceById(int id) async {
    final response = await _apiClient.getJson('/hotel-services/$id');
    return response['result'] as Map<String, dynamic>;
  }
}
