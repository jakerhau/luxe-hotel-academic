import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/hotel_service.dart';
import '../utils/app_constants.dart';

class HotelServiceApi {
  static const String baseUrl = '${AppConstants.apiBaseUrl}/hotel-services';

  /// Get all services for a hotel
  static Future<List<HotelService>> getAllServices(int hotelId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl?hotelId=$hotelId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final List<dynamic> services = data['result'] as List;
        return services.map((json) => HotelService.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load hotel services');
      }
    } catch (e) {
      throw Exception('Error fetching hotel services: $e');
    }
  }

  /// Get service by ID
  static Future<HotelService> getServiceById(int id, int hotelId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$id/hotel/$hotelId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return HotelService.fromJson(data['result']);
      } else {
        throw Exception('Service not found');
      }
    } catch (e) {
      throw Exception('Error fetching service: $e');
    }
  }

  /// Get services by status
  static Future<List<HotelService>> getServicesByStatus(
    String status,
    int hotelId,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/status/$status?hotelId=$hotelId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final List<dynamic> services = data['result'] as List;
        return services.map((json) => HotelService.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load services by status');
      }
    } catch (e) {
      throw Exception('Error fetching services by status: $e');
    }
  }

  /// Create new service
  static Future<HotelService> createService(HotelService service) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(service.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return HotelService.fromJson(data['result']);
      } else {
        final error = json.decode(utf8.decode(response.bodyBytes));
        throw Exception(error['message'] ?? 'Failed to create service');
      }
    } catch (e) {
      throw Exception('Error creating service: $e');
    }
  }

  /// Update service
  static Future<HotelService> updateService(
    int id,
    HotelService service,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(service.toJson()),
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return HotelService.fromJson(data['result']);
      } else {
        final error = json.decode(utf8.decode(response.bodyBytes));
        throw Exception(error['message'] ?? 'Failed to update service');
      }
    } catch (e) {
      throw Exception('Error updating service: $e');
    }
  }

  /// Delete service (soft delete)
  static Future<void> deleteService(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200) {
        final error = json.decode(utf8.decode(response.bodyBytes));
        throw Exception(error['message'] ?? 'Failed to delete service');
      }
    } catch (e) {
      throw Exception('Error deleting service: $e');
    }
  }
}
