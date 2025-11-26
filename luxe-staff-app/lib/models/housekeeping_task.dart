// ============================================
// LUXE STAFF APP - Housekeeping Task Model
// ============================================

class HousekeepingTask {
  final int id;
  final int hotelId;
  final int roomId;
  final String roomNumber;
  final String type; // CLEAN, INSPECT, TURN_DOWN
  final String state; // PENDING, IN_PROGRESS, DONE, SKIPPED
  final DateTime date;
  final String? notes;

  // Assignment info
  final int? assignedToId;
  final String? assignedToName;

  HousekeepingTask({
    required this.id,
    required this.hotelId,
    required this.roomId,
    required this.roomNumber,
    required this.type,
    required this.state,
    required this.date,
    this.notes,
    this.assignedToId,
    this.assignedToName,
  });

  factory HousekeepingTask.fromJson(Map<String, dynamic> json) {
    return HousekeepingTask(
      id: json['id'] as int,
      hotelId: json['hotelId'] as int,
      roomId: json['roomId'] as int,
      roomNumber: json['roomNumber'] as String,
      type: json['type'] as String,
      state: json['state'] as String,
      date: DateTime.parse(json['date'] as String),
      notes: json['notes'] as String?,
      assignedToId: json['assignedToId'] as int?,
      assignedToName: json['assignedToName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hotelId': hotelId,
      'roomId': roomId,
      'roomNumber': roomNumber,
      'type': type,
      'state': state,
      'date': date.toIso8601String(),
      'notes': notes,
      'assignedToId': assignedToId,
      'assignedToName': assignedToName,
    };
  }

  String get typeDisplay {
    switch (type) {
      case 'CLEAN':
        return 'Dọn phòng';
      case 'INSPECT':
        return 'Kiểm tra';
      case 'TURN_DOWN':
        return 'Chuẩn bị tối';
      default:
        return type;
    }
  }

  String get stateDisplay {
    switch (state) {
      case 'PENDING':
        return 'Chờ xử lý';
      case 'IN_PROGRESS':
        return 'Đang làm';
      case 'DONE':
        return 'Hoàn thành';
      case 'SKIPPED':
        return 'Bỏ qua';
      default:
        return state;
    }
  }
}
