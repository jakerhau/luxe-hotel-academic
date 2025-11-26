// ============================================
// LUXE STAFF APP - User Model
// ============================================

class User {
  final int id;
  final int hotelId;
  final String roleCode;
  final String citizenId;
  final String? email;
  final String? phone;
  final String fullName;
  final bool isActive;
  final DateTime createdAt;
  final List<int>? accessibleHotelIds; // Hotels this user can access
  final int? port; // Port for P2P connection (support devices)

  User({
    required this.id,
    required this.hotelId,
    required this.roleCode,
    required this.citizenId,
    this.email,
    this.phone,
    required this.fullName,
    this.isActive = true,
    required this.createdAt,
    this.accessibleHotelIds,
    this.port,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      hotelId: json['hotelId'] as int? ?? json['hotel_id'] as int,
      roleCode: json['roleCode'] as String,
      citizenId: json['citizenId'] as String,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      fullName: json['fullName'] as String? ?? json['full_name'] as String,
      isActive: json['isActive'] as bool? ?? json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(
        json['createdAt'] as String? ?? json['created_at'] as String,
      ),
      accessibleHotelIds:
          (json['accessibleHotelIds'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          (json['accessible_hotel_ids'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList(),
      port: json['port'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hotel_id': hotelId,
      'hotelId': hotelId,
      'roleCode': roleCode,
      'citizenId': citizenId,
      'email': email,
      'phone': phone,
      'full_name': fullName,
      'fullName': fullName,
      'is_active': isActive,
      'isActive': isActive,
      'created_at': createdAt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'accessible_hotel_ids': accessibleHotelIds,
      'accessibleHotelIds': accessibleHotelIds,
      'port': port,
    };
  }

  // Check if user has admin role (IT or Manager)
  bool get isAdmin => roleCode == 'IT' || roleCode == 'MANAGER';

  // Check if user is IT
  bool get isIT => roleCode == 'IT';

  // Check if user is Manager
  bool get isManager => roleCode == 'MANAGER';
}
