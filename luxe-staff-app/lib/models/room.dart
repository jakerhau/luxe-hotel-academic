// ============================================
// HO_SU_CONNECT - Room Model
// ============================================

class Room {
  final int id;
  final String number;
  final String state; // AVAILABLE, OCCUPIED, MAINTENANCE, DIRTY
  final String floor;
  final String? entryCode;
  final int hotelId;
  final String hotelName;
  final int roomTypeId;
  final String roomTypeName;
  final String roomTypeCode;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Room({
    required this.id,
    required this.number,
    required this.state,
    required this.floor,
    this.entryCode,
    required this.hotelId,
    required this.hotelName,
    required this.roomTypeId,
    required this.roomTypeName,
    required this.roomTypeCode,
    this.createdAt,
    this.updatedAt,
  });

  Room copyWith({
    int? id,
    String? number,
    String? state,
    String? floor,
    String? entryCode,
    int? hotelId,
    String? hotelName,
    int? roomTypeId,
    String? roomTypeName,
    String? roomTypeCode,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Room(
      id: id ?? this.id,
      number: number ?? this.number,
      state: state ?? this.state,
      floor: floor ?? this.floor,
      entryCode: entryCode ?? this.entryCode,
      hotelId: hotelId ?? this.hotelId,
      hotelName: hotelName ?? this.hotelName,
      roomTypeId: roomTypeId ?? this.roomTypeId,
      roomTypeName: roomTypeName ?? this.roomTypeName,
      roomTypeCode: roomTypeCode ?? this.roomTypeCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id'] as int,
      number: (json['number'] ?? '') as String,
      state: (json['state'] ?? 'AVAILABLE') as String,
      floor: (json['floor'] ?? '') as String,
      entryCode: json['entryCode'] as String?,
      hotelId: json['hotelId'] as int? ?? 0,
      hotelName: (json['hotelName'] ?? '') as String,
      roomTypeId: json['roomTypeId'] as int? ?? 0,
      roomTypeName: (json['roomTypeName'] ?? '') as String,
      roomTypeCode: (json['roomTypeCode'] ?? '') as String,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'roomTypeId': roomTypeId,
      'number': number,
      'floor': floor,
      'entryCode': entryCode,
      'state': state,
    };
  }

  @override
  String toString() =>
      'Room(id: $id, number: $number, state: $state, roomTypeName: $roomTypeName)';
}
