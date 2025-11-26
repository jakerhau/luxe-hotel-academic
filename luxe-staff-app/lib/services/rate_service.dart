import 'package:ho_su_connect/models/rate.dart';
import 'package:ho_su_connect/services/api_client.dart';

class RateService {
  final ApiClient apiClient;

  RateService(this.apiClient);

  Future<List<Rate>> getAllRates(int hotelId) async {
    try {
      final response = await apiClient.getJson('/hotels/$hotelId/rates');
      final result = response['result'] as List<dynamic>? ?? [];
      return result
          .map((e) => Rate.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch rates: $e');
    }
  }

  Future<Rate> getRateById(int hotelId, int rateId) async {
    try {
      final response = await apiClient.getJson(
        '/hotels/$hotelId/rates/$rateId',
      );
      final result = response['result'] as Map<String, dynamic>;
      return Rate.fromJson(result);
    } catch (e) {
      throw Exception('Failed to fetch rate: $e');
    }
  }

  Future<List<Rate>> getRatesByRoomType(int hotelId, int roomTypeId) async {
    try {
      final response = await apiClient.getJson(
        '/hotels/$hotelId/rates/room-types/$roomTypeId',
      );
      final result = response['result'] as List<dynamic>? ?? [];
      return result
          .map((e) => Rate.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch rates by room type: $e');
    }
  }

  Future<List<Rate>> getRatesByDateRange(
    int hotelId,
    int roomTypeId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final startStr = startDate.toIso8601String().split('T')[0];
      final endStr = endDate.toIso8601String().split('T')[0];
      final response = await apiClient.getJson(
        '/hotels/$hotelId/rates/room-types/$roomTypeId/date-range'
        '?startDate=$startStr&endDate=$endStr',
      );
      final result = response['result'] as List<dynamic>? ?? [];
      return result
          .map((e) => Rate.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch rates by date range: $e');
    }
  }

  Future<Rate> createRate({
    required int hotelId,
    required int roomTypeId,
    required int ratePlanId,
    required DateTime date,
    required double price,
    String currency = 'VND',
  }) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];
      final response = await apiClient.postJson('/hotels/$hotelId/rates', {
        'roomTypeId': roomTypeId,
        'ratePlanId': ratePlanId,
        'date': dateStr,
        'price': price,
        'currency': currency,
      });
      final result = response['result'] as Map<String, dynamic>;
      return Rate.fromJson(result);
    } catch (e) {
      throw Exception('Failed to create rate: $e');
    }
  }

  Future<Rate> updateRate(
    int hotelId,
    int rateId, {
    double? price,
    String? currency,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (price != null) body['price'] = price;
      if (currency != null) body['currency'] = currency;

      final response = await apiClient.putJson(
        '/hotels/$hotelId/rates/$rateId',
        body,
      );
      final result = response['result'] as Map<String, dynamic>;
      return Rate.fromJson(result);
    } catch (e) {
      throw Exception('Failed to update rate: $e');
    }
  }

  Future<void> deleteRate(int hotelId, int rateId) async {
    try {
      await apiClient.delete('/hotels/$hotelId/rates/$rateId');
    } catch (e) {
      throw Exception('Failed to delete rate: $e');
    }
  }
}
