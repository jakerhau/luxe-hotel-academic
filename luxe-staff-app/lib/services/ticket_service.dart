import 'api_client.dart';

class TicketService {
  final ApiClient _apiClient = ApiClient();

  // ==========================================
  // SELL TICKETS
  // ==========================================

  /// POST /pms/tickets/sell
  Future<Map<String, dynamic>> sellTickets({
    required int serviceId,
    required int quantity,
    required String paymentType, // "CASH" or "FOLIO"
    String? roomNumber,
    String? cardCode,
    int? bookingId,
  }) async {
    final response = await _apiClient.postJson('/pms/tickets/sell', {
      'serviceId': serviceId,
      'quantity': quantity,
      'paymentType': paymentType,
      if (roomNumber != null) 'roomNumber': roomNumber,
      if (cardCode != null) 'cardCode': cardCode,
      if (bookingId != null) 'bookingId': bookingId,
    });
    return response['result'] as Map<String, dynamic>;
  }

  // ==========================================
  // REDEEM TICKETS
  // ==========================================

  /// POST /pms/tickets/redeem
  Future<Map<String, dynamic>> redeemTicket({
    required String qrToken,
    required String location,
    String? note,
  }) async {
    final response = await _apiClient.postJson('/pms/tickets/redeem', {
      'qrToken': qrToken,
      'location': location,
      if (note != null) 'note': note,
    });
    return response['result'] as Map<String, dynamic>;
  }
}
