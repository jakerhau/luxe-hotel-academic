class Inventory {
  final int id;
  final int hotelId;
  final int roomTypeId;
  final String roomTypeName;
  final DateTime date;
  final int allotment;
  final int available;
  final int booked;

  Inventory({
    required this.id,
    required this.hotelId,
    required this.roomTypeId,
    required this.roomTypeName,
    required this.date,
    required this.allotment,
    required this.available,
    required this.booked,
  });

  factory Inventory.fromJson(Map<String, dynamic> json) {
    return Inventory(
      id: json['id'] as int? ?? 0,
      hotelId: json['hotelId'] as int? ?? 0,
      roomTypeId: json['roomTypeId'] as int? ?? 0,
      roomTypeName: json['roomTypeName'] as String? ?? '',
      date: json['date'] != null
          ? DateTime.parse(json['date'] as String)
          : DateTime.now(),
      allotment: json['allotment'] as int? ?? 0,
      available: json['available'] as int? ?? 0,
      booked: json['booked'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hotelId': hotelId,
      'roomTypeId': roomTypeId,
      'roomTypeName': roomTypeName,
      'date': date.toIso8601String().split('T')[0],
      'allotment': allotment,
      'available': available,
      'booked': booked,
    };
  }

  Inventory copyWith({
    int? id,
    int? hotelId,
    int? roomTypeId,
    String? roomTypeName,
    DateTime? date,
    int? allotment,
    int? available,
    int? booked,
  }) {
    return Inventory(
      id: id ?? this.id,
      hotelId: hotelId ?? this.hotelId,
      roomTypeId: roomTypeId ?? this.roomTypeId,
      roomTypeName: roomTypeName ?? this.roomTypeName,
      date: date ?? this.date,
      allotment: allotment ?? this.allotment,
      available: available ?? this.available,
      booked: booked ?? this.booked,
    );
  }

  @override
  String toString() =>
      'Inventory(id: $id, roomTypeName: $roomTypeName, '
      'date: $date, allotment: $allotment, available: $available, booked: $booked)';
}
