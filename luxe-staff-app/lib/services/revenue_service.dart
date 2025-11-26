import 'package:ho_su_connect/models/revenue_calendar_day.dart';
import 'package:ho_su_connect/models/revenue_update_request.dart';
import 'package:ho_su_connect/services/api_client.dart';

class RevenueService {
  final ApiClient _apiClient = ApiClient();

  // GET /hotels/{hotelId}/revenue/calendar
  Future<List<RevenueCalendarDay>> getRevenueCalendar(
    int hotelId,
    String startDate,
    String endDate,
  ) async {
    final response = await _apiClient.getJson(
      '/hotels/$hotelId/revenue/calendar?start_date=$startDate&end_date=$endDate',
    );
    final List<dynamic> data = response['result'] as List<dynamic>;
    return data.map((json) => RevenueCalendarDay.fromJson(json)).toList();
  }

  // POST /hotels/{hotelId}/revenue/update
  Future<void> updateRevenue(
    int hotelId,
    RevenueUpdateRequest updateRequest,
  ) async {
    await _apiClient.postJson(
      '/hotels/$hotelId/revenue/update?hotelId=$hotelId',
      updateRequest.toJson(),
    );
  }
}
