// ============================================
// LUXE STAFF APP - Employee Model
// ============================================
// Employee data model for staff management

/// Employee Model
/// Represents a staff member in the system
class Employee {
  final int id;
  final int hotelId;
  final String hotelName;
  final String roleCode;
  final String roleName;
  final String citizenId;
  final String fullName;
  final String email;
  final String phone;
  final int? port; // Support device port (Frontdesk/Outlet only)
  final bool isActive;
  final DateTime createdAt;

  Employee({
    required this.id,
    required this.hotelId,
    required this.hotelName,
    required this.roleCode,
    required this.roleName,
    required this.citizenId,
    required this.fullName,
    required this.email,
    required this.phone,
    this.port,
    required this.isActive,
    required this.createdAt,
  });

  /// Create Employee from JSON
  factory Employee.fromJson(Map<String, dynamic> json) {
    // Defensive parsing: some backend fields may be null. Provide sensible defaults
    final idVal = json['id'];
    final hotelIdVal = json['hotelId'];
    final createdAtRaw = json['createdAt'];

    String safeString(dynamic v) {
      if (v == null) return '';
      return v is String ? v : v.toString();
    }

    DateTime parseDate(dynamic v) {
      if (v == null) return DateTime.fromMillisecondsSinceEpoch(0);
      if (v is String) {
        final dt = DateTime.tryParse(v);
        return dt ?? DateTime.fromMillisecondsSinceEpoch(0);
      }
      return DateTime.fromMillisecondsSinceEpoch(0);
    }

    return Employee(
      id: idVal is int ? idVal : int.tryParse(safeString(idVal)) ?? 0,
      hotelId: hotelIdVal is int
          ? hotelIdVal
          : int.tryParse(safeString(hotelIdVal)) ?? 0,
      hotelName: safeString(json['hotelName']),
      roleCode: safeString(json['roleCode']) != ''
          ? safeString(json['roleCode'])
          : 'role-unknown',
      roleName: safeString(json['roleName']),
      citizenId: safeString(json['citizenId']),
      fullName: safeString(json['fullName']),
      email: safeString(json['email']),
      phone: safeString(json['phone']),
      port: json['port'] is int
          ? json['port'] as int
          : (json['port'] == null
                ? null
                : int.tryParse(safeString(json['port']))),
      isActive: json['isActive'] as bool? ?? true,
      createdAt: parseDate(createdAtRaw),
    );
  }

  /// Convert Employee to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hotelId': hotelId,
      'hotelName': hotelName,
      'roleCode': roleCode,
      'roleName': roleName,
      'citizenId': citizenId,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'port': port,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Create a copy with updated fields
  Employee copyWith({
    int? id,
    int? hotelId,
    String? hotelName,
    String? roleCode,
    String? roleName,
    String? citizenId,
    String? fullName,
    String? email,
    String? phone,
    int? port,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Employee(
      id: id ?? this.id,
      hotelId: hotelId ?? this.hotelId,
      hotelName: hotelName ?? this.hotelName,
      roleCode: roleCode ?? this.roleCode,
      roleName: roleName ?? this.roleName,
      citizenId: citizenId ?? this.citizenId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      port: port ?? this.port,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Get email domain from role code
  /// role-admin -> @admin.luxe.vn
  static String getEmailDomainFromRoleCode(String roleCode) {
    // Extract role name from role code (e.g., "role-admin" -> "admin")
    final roleName = roleCode.startsWith('role-')
        ? roleCode.substring(5)
        : roleCode;
    return '@$roleName.luxe.vn';
  }

  /// Generate email from prefix and role code
  static String generateEmail(String emailPrefix, String roleCode) {
    return '$emailPrefix${getEmailDomainFromRoleCode(roleCode)}';
  }
}

/// DTO for creating new employee
class CreateEmployeeDto {
  final String fullName;
  final String email;
  final String password;
  final int hotelId;
  final String roleName;
  final String citizenId;
  final String phone;
  final int? port;

  CreateEmployeeDto({
    required this.fullName,
    required this.email,
    required this.password,
    required this.hotelId,
    required this.roleName,
    required this.citizenId,
    required this.phone,
    this.port,
  });

  Map<String, dynamic> toJson() {
    final json = {
      'fullName': fullName,
      'email': email,
      'password': password,
      'hotelId': hotelId,
      'roleName': roleName,
      'citizenId': citizenId,
      'phone': phone,
    };

    if (port != null) {
      json['port'] = port!;
    }

    return json;
  }
}

/// DTO for updating employee
class UpdateEmployeeDto {
  final String? fullName;
  final String? phone;
  final int? hotelId;
  final String? roleName;
  final int? port;
  final bool? clearPort; // Flag to explicitly clear port (set to null)

  UpdateEmployeeDto({
    this.fullName,
    this.phone,
    this.hotelId,
    this.roleName,
    this.port,
    this.clearPort = false,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};

    if (fullName != null) json['fullName'] = fullName;
    if (phone != null) json['phone'] = phone;
    if (hotelId != null) json['hotelId'] = hotelId;
    if (roleName != null) json['roleName'] = roleName;

    // Include port in JSON if:
    // 1. clearPort is true (to clear port in DB)
    // 2. port has a value
    if (clearPort == true) {
      json['port'] = null; // Explicitly clear port
    } else if (port != null) {
      json['port'] = port;
    }

    return json;
  }
}
