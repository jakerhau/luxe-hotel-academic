// ============================================
// LUXE STAFF APP - Service Request Model
// ============================================

class ServiceRequest {
  final int id;
  final int bookingId;
  final String bookingCode;
  final String? roomNumber;
  final String
  category; // HOUSEKEEPING, MAINTENANCE, FOOD_BEVERAGE, CONCIERGE, OTHER
  final String state; // OPEN, IN_PROGRESS, RESOLVED, CANCELLED
  final String? customerNote;
  final DateTime createdAt;
  final DateTime? updatedAt;

  // Assignment info
  final int? assignedToId;
  final String? assignedToName;
  final DateTime? assignedAt;

  ServiceRequest({
    required this.id,
    required this.bookingId,
    required this.bookingCode,
    this.roomNumber,
    required this.category,
    required this.state,
    this.customerNote,
    required this.createdAt,
    this.updatedAt,
    this.assignedToId,
    this.assignedToName,
    this.assignedAt,
  });

  factory ServiceRequest.fromJson(Map<String, dynamic> json) {
    return ServiceRequest(
      id: json['id'] as int,
      bookingId: json['bookingId'] as int,
      bookingCode: json['bookingCode'] as String,
      roomNumber: json['roomNumber'] as String?,
      category: json['category'] as String,
      state: json['state'] as String,
      customerNote: json['customerNote'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      assignedToId: json['assignedToId'] as int?,
      assignedToName: json['assignedToName'] as String?,
      assignedAt: json['assignedAt'] != null
          ? DateTime.parse(json['assignedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookingId': bookingId,
      'bookingCode': bookingCode,
      'roomNumber': roomNumber,
      'category': category,
      'state': state,
      'customerNote': customerNote,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'assignedToId': assignedToId,
      'assignedToName': assignedToName,
      'assignedAt': assignedAt?.toIso8601String(),
    };
  }

  String get categoryDisplay {
    switch (category) {
      case 'HOUSEKEEPING':
        return 'Dọn phòng';
      case 'MAINTENANCE':
        return 'Bảo trì';
      case 'FOOD_BEVERAGE':
        return 'Ăn uống';
      case 'CONCIERGE':
        return 'Tư vấn';
      default:
        return 'Khác';
    }
  }

  String get stateDisplay {
    switch (state) {
      case 'OPEN':
        return 'Mới';
      case 'IN_PROGRESS':
        return 'Đang xử lý';
      case 'RESOLVED':
        return 'Đã xong';
      case 'CANCELLED':
        return 'Đã hủy';
      default:
        return state;
    }
  }
}
