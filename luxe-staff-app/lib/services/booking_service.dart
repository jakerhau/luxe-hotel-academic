import 'package:ho_su_connect/models/booking.dart';
import 'package:ho_su_connect/models/room.dart';
import 'package:ho_su_connect/services/api_client.dart';

class BookingService {
  final ApiClient _apiClient = ApiClient();

  // ==========================================
  // SEARCH & RETRIEVE BOOKINGS
  // ==========================================

  // GET /pms/front-desk/search?keyword={keyword}
  // If keyword is empty, backend returns all bookings
  Future<List<Booking>> searchBookings(String keyword) async {
    String url = '/pms/front-desk/search';
    if (keyword.isNotEmpty) {
      url += '?keyword=$keyword';
    }
    final response = await _apiClient.getJson(url);
    final List<dynamic> data = response['result'] as List<dynamic>;
    return data.map((json) => Booking.fromJson(json)).toList();
  }

  // GET /public/bookings/{bookingCode}
  Future<Booking> getBookingByCode(String bookingCode) async {
    final response = await _apiClient.getJson('/public/bookings/$bookingCode');
    return Booking.fromJson(response['result']);
  }

  // GET /pms/front-desk/arrivals?date=YYYY-MM-DD
  Future<List<Booking>> getArrivals([DateTime? date]) async {
    String url = '/pms/front-desk/arrivals';
    if (date != null) {
      final dateStr = date.toIso8601String().split('T')[0];
      url += '?date=$dateStr';
    }
    final response = await _apiClient.getJson(url);
    final List<dynamic> data = response['result'] as List<dynamic>;
    return data.map((json) => Booking.fromJson(json)).toList();
  }

  // GET /pms/front-desk/departures?date=YYYY-MM-DD
  Future<List<Booking>> getDepartures([DateTime? date]) async {
    String url = '/pms/front-desk/departures';
    if (date != null) {
      final dateStr = date.toIso8601String().split('T')[0];
      url += '?date=$dateStr';
    }
    final response = await _apiClient.getJson(url);
    final List<dynamic> data = response['result'] as List<dynamic>;
    return data.map((json) => Booking.fromJson(json)).toList();
  }

  // GET /pms/front-desk/in-house
  Future<List<Booking>> getInHouse() async {
    final response = await _apiClient.getJson('/pms/front-desk/in-house');
    final List<dynamic> data = response['result'] as List<dynamic>;
    return data.map((json) => Booking.fromJson(json)).toList();
  }

  // GET /pms/bookings/{id}
  Future<Booking> getBookingById(int bookingId) async {
    final response = await _apiClient.getJson('/pms/bookings/$bookingId');
    return Booking.fromJson(response['result']);
  }

  // ==========================================
  // CHECK-IN & CHECK-OUT
  // ==========================================

  // POST /pms/front-desk/check-in/{bookingCode}
  // Request Body: { "roomId": 123, "cardContent": "encoded_card_data" }
  Future<Booking> checkIn(
    String bookingCode, {
    required int roomId,
    String? cardContent,
  }) async {
    final response = await _apiClient.postJson(
      '/pms/front-desk/check-in/$bookingCode',
      {'roomId': roomId, if (cardContent != null) 'cardContent': cardContent},
    );
    return Booking.fromJson(response['result']);
  }

  // POST /pms/front-desk/check-out/{bookingCode}
  // Request Body: { "cardReturned": true }
  Future<Map<String, dynamic>> checkOut(
    String bookingCode, {
    bool cardReturned = true,
  }) async {
    final response = await _apiClient.postJson(
      '/pms/front-desk/check-out/$bookingCode',
      {'cardReturned': cardReturned},
    );
    return response['result'] as Map<String, dynamic>;
  }

  // ==========================================
  // WALK-IN BOOKING (Đặt phòng ngay tại chỗ)
  // ==========================================

  // POST /pms/front-desk/walk-in
  // Creates a new booking for walk-in guests
  Future<Booking> createWalkInBooking({
    required int hotelId,
    required int roomTypeId,
    required int ratePlanId,
    required DateTime checkinDate,
    required DateTime checkoutDate,
    required int adults,
    int children = 0,
    required String guestName,
    required String guestPhone,
    String? guestEmail,
    String? guestCitizenId,
  }) async {
    final response = await _apiClient.postJson('/pms/front-desk/walk-in', {
      'hotelId': hotelId,
      'roomTypeId': roomTypeId,
      'ratePlanId': ratePlanId,
      'checkinDate': checkinDate.toIso8601String().split('T')[0],
      'checkoutDate': checkoutDate.toIso8601String().split('T')[0],
      'adults': adults,
      'children': children,
      'guestName': guestName,
      'guestPhone': guestPhone,
      if (guestEmail != null) 'guestEmail': guestEmail,
      if (guestCitizenId != null) 'guestCitizenId': guestCitizenId,
    });
    return Booking.fromJson(response['result']);
  }

  // ==========================================
  // ROOM ASSIGNMENT
  // ==========================================

  // GET /pms/front-desk/available-rooms?roomTypeId=X&date=YYYY-MM-DD
  // Gets available rooms for a specific room type on a specific date
  Future<List<Room>> getAvailableRooms({
    required int roomTypeId,
    required DateTime date,
  }) async {
    final dateStr = date.toIso8601String().split('T')[0];
    final response = await _apiClient.getJson(
      '/pms/front-desk/available-rooms?roomTypeId=$roomTypeId&date=$dateStr',
    );
    final List<dynamic> data = response['result'] as List<dynamic>;
    return data.map((json) => Room.fromJson(json)).toList();
  }

  // ==========================================
  // FOLIO MANAGEMENT
  // ==========================================

  // GET /public/bookings/{bookingCode}/details
  // Gets booking details including folio lines (same endpoint as Guest Web)
  Future<Map<String, dynamic>> getBookingDetails(String bookingCode) async {
    final response = await _apiClient.getJson(
      '/public/bookings/$bookingCode/details',
    );
    print('Booking details response for $bookingCode: $response');
    return response['result'] as Map<String, dynamic>;
  }

  // GET folio by booking code - uses booking details endpoint
  Future<Map<String, dynamic>> getFolioByCode(String bookingCode) async {
    final details = await getBookingDetails(bookingCode);

    // Extract folio lines from booking details
    final folioLines = details['folioLines'] as List<dynamic>? ?? [];

    return {
      'bookingCode': bookingCode,
      'lines': folioLines.map((line) {
        return {
          'id': line['id'],
          'lineType': line['lineType'],
          'date': line['date'],
          'description': line['description'],
          'quantity': line['quantity'] ?? 1,
          'unitPrice': line['unitPrice'] ?? 0.0,
          'amount': line['amount'] ?? 0.0,
        };
      }).toList(),
    };
  }

  // POST /pms/front-desk/folio/{bookingCode}/charges
  // Add a charge line to folio
  Future<void> addFolioCharge({
    required String bookingCode,
    required String description,
    required double amount,
    int qty = 1,
  }) async {
    await _apiClient.postJson('/pms/front-desk/folio/$bookingCode/charges', {
      'description': description,
      'amount': amount,
      'qty': qty,
    });
  }

  // ==========================================
  // AVAILABILITY CHECK (for walk-in)
  // ==========================================

  // GET /public/availability?checkin_date=X&checkout_date=Y&adults=Z
  Future<List<Map<String, dynamic>>> checkAvailability({
    required int hotelId,
    required DateTime checkinDate,
    required DateTime checkoutDate,
    required int adults,
    int children = 0,
  }) async {
    final checkin = checkinDate.toIso8601String().split('T')[0];
    final checkout = checkoutDate.toIso8601String().split('T')[0];

    final url =
        '/public/hotels/$hotelId/availability?checkin_date=$checkin&checkout_date=$checkout&adults=$adults&children=$children&hotel_id=$hotelId';

    final response = await _apiClient.getJson(url);
    final List<dynamic> data = response['result'] as List<dynamic>;
    return data.map((e) => e as Map<String, dynamic>).toList();
  }

  // ==========================================
  // BOOKING ROOMS
  // ==========================================

  // GET /public/bookings/{bookingId}/rooms
  // Get rooms assigned to a booking
  Future<List<Map<String, dynamic>>> getBookingRooms(int bookingId) async {
    final response = await _apiClient.getJson(
      '/public/bookings/$bookingId/rooms',
    );
    final List<dynamic> data = response['result'] as List<dynamic>;
    return data.map((e) => e as Map<String, dynamic>).toList();
  }
}
