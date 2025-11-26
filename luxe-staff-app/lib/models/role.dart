// ============================================
// LUXE STAFF APP - Role Model
// ============================================

class Role {
  final String code;
  final String name;
  final String? description;
  final List<String> permissions;

  Role({
    required this.code,
    required this.name,
    this.description,
    this.permissions = const [],
  });

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      code: json['code'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      permissions:
          (json['permissions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'description': description,
      'permissions': permissions,
    };
  }

  /// Get email domain for this role
  /// role-admin -> @admin.luxe.vn
  String get emailDomain {
    final roleName = code.startsWith('role-')
        ? code.substring(5)
        : code.toLowerCase();
    return '@$roleName.luxe.vn';
  }

  /// Check if this is a customer role
  bool get isCustomerRole => code == 'role-customer';

  /// Check if this is a staff role (not customer)
  bool get isStaffRole => !isCustomerRole;

  // Predefined roles
  static const String it = 'IT';
  static const String manager = 'MANAGER';
  static const String frontDesk = 'FRONT_DESK';
  static const String serviceDesk = 'SERVICE_DESK';
  static const String outlet = 'OUTLET';
  static const String housekeeping = 'HOUSEKEEPING';

  static const String itRoleCode = 'role-it';
  static const String managerRoleCode = 'role-manager';
  static const String frontDeskRoleCode = 'role-frontdesk';
  static const String serviceDeskRoleCode = 'role-service-desk';
  static const String outletRoleCode = 'role-outlet-staff';
  static const String housekeepingRoleCode = 'role-housekeeping';
  static const String customerRoleCode = 'role-customer';

  // Role display info
  static Map<String, RoleInfo> get roleInfo => {
    it: RoleInfo(
      name: 'IT',
      description: 'Quản trị hệ thống',
      color: 0xFF0D47A1,
      icon: '💻',
    ),
    manager: RoleInfo(
      name: 'Manager',
      description: 'Quản lý khách sạn',
      color: 0xFF6A1B9A,
      icon: '📊',
    ),
    frontDesk: RoleInfo(
      name: 'Front Desk',
      description: 'Lễ tân',
      color: 0xFF1976D2,
      icon: '🏨',
    ),
    serviceDesk: RoleInfo(
      name: 'Service Desk',
      description: 'Bộ phận hỗ trợ',
      color: 0xFF0288D1,
      icon: '🛎️',
    ),
    outlet: RoleInfo(
      name: 'Outlet',
      description: 'Điểm dịch vụ',
      color: 0xFF00796B,
      icon: '🍽️',
    ),
    housekeeping: RoleInfo(
      name: 'Housekeeping',
      description: 'Dọn phòng',
      color: 0xFF388E3C,
      icon: '🧹',
    ),
  };
}

class RoleInfo {
  final String name;
  final String description;
  final int color;
  final String icon;

  RoleInfo({
    required this.name,
    required this.description,
    required this.color,
    required this.icon,
  });
}
