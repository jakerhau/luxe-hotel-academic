// ============================================
// LUXE STAFF APP - Booking Model
// ============================================

class Booking {
  final int id;
  final String code;
  final int? hotelId;
  final String? hotelName;
  final int? customerId;
  final int? roomTypeId;
  final String? roomTypeName;
  final int? ratePlanId;
  final String? ratePlanName;
  final String? packageName;
  final int? qty;
  final DateTime checkinDate;
  final DateTime checkoutDate;
  final int? adults;
  final int? children;
  final String
  state; // PENDING, CONFIRMED, CHECKED_IN, CHECKED_OUT, CANCELLED, RESERVED
  final String? channel; // DIRECT, OTA, PHONE, WALK_IN
  final double totalPrice;
  final String currency;
  final Map<String, dynamic>? policySnapshotJson;
  final DateTime? createdAt;

  // Guest info
  final String? guestName;
  final String? guestPhone;
  final String? guestEmail;

  Booking({
    required this.id,
    required this.code,
    this.hotelId,
    this.hotelName,
    this.customerId,
    this.roomTypeId,
    this.roomTypeName,
    this.ratePlanId,
    this.ratePlanName,
    this.packageName,
    this.qty,
    required this.checkinDate,
    required this.checkoutDate,
    this.adults,
    this.children,
    required this.state,
    this.channel,
    required this.totalPrice,
    required this.currency,
    this.policySnapshotJson,
    this.createdAt,
    this.guestName,
    this.guestPhone,
    this.guestEmail,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as int? ?? 0,
      code: json['code'] as String? ?? '',
      hotelId: json['hotelId'] as int?,
      hotelName: json['hotelName'] as String?,
      customerId: json['customerId'] as int?,
      roomTypeId: json['roomTypeId'] as int?,
      roomTypeName: json['roomTypeName'] as String?,
      ratePlanId: json['ratePlanId'] as int?,
      ratePlanName: json['ratePlanName'] as String?,
      packageName: json['packageName'] as String?,
      qty: json['qty'] as int?,
      checkinDate: json['checkinDate'] != null
          ? DateTime.parse(json['checkinDate'] as String)
          : DateTime.now(),
      checkoutDate: json['checkoutDate'] != null
          ? DateTime.parse(json['checkoutDate'] as String)
          : DateTime.now(),
      adults: json['adults'] as int?,
      children: json['children'] as int?,
      state: json['state'] as String? ?? 'RESERVED',
      channel: json['channel'] as String?,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'VND',
      policySnapshotJson: json['policySnapshotJson'] as Map<String, dynamic>?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      guestName: json['guestName'] as String?,
      guestPhone: json['guestPhone'] as String?,
      guestEmail: json['guestEmail'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'hotelId': hotelId,
      'hotelName': hotelName,
      'customerId': customerId,
      'roomTypeId': roomTypeId,
      'roomTypeName': roomTypeName,
      'ratePlanId': ratePlanId,
      'ratePlanName': ratePlanName,
      'packageName': packageName,
      'qty': qty,
      'checkinDate': checkinDate.toIso8601String(),
      'checkoutDate': checkoutDate.toIso8601String(),
      'adults': adults,
      'children': children,
      'state': state,
      'channel': channel,
      'totalPrice': totalPrice,
      'currency': currency,
      'policySnapshotJson': policySnapshotJson,
      'createdAt': createdAt?.toIso8601String(),
      'guestName': guestName,
      'guestPhone': guestPhone,
      'guestEmail': guestEmail,
    };
  }

  int get nights => checkoutDate.difference(checkinDate).inDays;

  bool get isArrivalToday {
    final today = DateTime.now();
    return checkinDate.year == today.year &&
        checkinDate.month == today.month &&
        checkinDate.day == today.day;
  }

  bool get isDepartureToday {
    final today = DateTime.now();
    return checkoutDate.year == today.year &&
        checkoutDate.month == today.month &&
        checkoutDate.day == today.day;
  }

  String get stateLabel {
    switch (state) {
      case 'RESERVED':
        return 'Đã đặt';
      case 'CHECKED_IN':
        return 'Đang ở';
      case 'CHECKED_OUT':
        return 'Đã trả phòng';
      case 'CANCELLED':
        return 'Đã hủy';
      case 'CONFIRMED':
        return 'Đã xác nhận';
      case 'PENDING':
        return 'Chờ xử lý';
      default:
        return state;
    }
  }
}
