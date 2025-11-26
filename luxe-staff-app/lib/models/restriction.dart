/// Model cho Revenue Management Restrictions
/// Dùng để quản lý các quy định bán phòng theo ngày
class Restriction {
  final int id;
  final int hotelId;
  final int? roomTypeId; // null = áp dụng cho tất cả room types
  final DateTime date;
  final bool stopSell; // Ngừng bán
  final bool cta; // Closed to Arrival - không nhận khách đến
  final bool ctd; // Closed to Departure - không cho khách đi
  final int? minLos; // Minimum Length of Stay
  final int? maxLos; // Maximum Length of Stay
  final DateTime createdAt;
  final DateTime? updatedAt;

  Restriction({
    required this.id,
    required this.hotelId,
    this.roomTypeId,
    required this.date,
    this.stopSell = false,
    this.cta = false,
    this.ctd = false,
    this.minLos,
    this.maxLos,
    required this.createdAt,
    this.updatedAt,
  });

  factory Restriction.fromJson(Map<String, dynamic> json) {
    return Restriction(
      id: json['id'],
      hotelId: json['hotel_id'],
      roomTypeId: json['room_type_id'],
      date: DateTime.parse(json['date']),
      stopSell: json['stop_sell'] ?? false,
      cta: json['cta'] ?? false,
      ctd: json['ctd'] ?? false,
      minLos: json['min_los'],
      maxLos: json['max_los'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hotel_id': hotelId,
      'room_type_id': roomTypeId,
      'date': date.toIso8601String().split('T')[0], // YYYY-MM-DD only
      'stop_sell': stopSell,
      'cta': cta,
      'ctd': ctd,
      'min_los': minLos,
      'max_los': maxLos,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  // Helper method - kiểm tra có restriction nào active không
  bool get hasRestrictions =>
      stopSell || cta || ctd || minLos != null || maxLos != null;

  // Copy with method để tạo bản sao với một số field thay đổi
  Restriction copyWith({
    int? id,
    int? hotelId,
    int? roomTypeId,
    DateTime? date,
    bool? stopSell,
    bool? cta,
    bool? ctd,
    int? minLos,
    int? maxLos,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Restriction(
      id: id ?? this.id,
      hotelId: hotelId ?? this.hotelId,
      roomTypeId: roomTypeId ?? this.roomTypeId,
      date: date ?? this.date,
      stopSell: stopSell ?? this.stopSell,
      cta: cta ?? this.cta,
      ctd: ctd ?? this.ctd,
      minLos: minLos ?? this.minLos,
      maxLos: maxLos ?? this.maxLos,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
