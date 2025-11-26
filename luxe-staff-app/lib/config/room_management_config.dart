// ============================================
// HO_SU_CONNECT - Room Management Config
// ============================================

/// Cấu hình tập trung cho Room Management Screen
class RoomManagementConfig {
  // ==================== STATE LABELS ====================
  /// Ánh xạ state phòng sang tiếng Việt
  static const Map<String, String> stateLabels = {
    'AVAILABLE': 'Có sẵn',
    'OCCUPIED': 'Đã chiếm dụng',
    'MAINTENANCE': 'Bảo trì',
    'DIRTY': 'Chưa dọn',
  };

  /// Lấy nhãn trạng thái phòng (tiếng Việt)
  static String getStateLabel(String state) {
    return stateLabels[state] ?? state;
  }

  /// Màu cho từng trạng thái
  static const Map<String, int> stateColors = {
    'AVAILABLE': 0xFF4CAF50, // Xanh
    'OCCUPIED': 0xFF2196F3, // Xanh dương
    'MAINTENANCE': 0xFFFFC107, // Vàng
    'DIRTY': 0xFFFF5722, // Cam
  };

  /// Lấy màu cho trạng thái
  static int getStateColor(String state) {
    return stateColors[state] ?? 0xFF9E9E9E;
  }

  // ==================== VALIDATION ====================
  static const int minRoomNumber = 1;
  static const int maxRoomNumber = 9999;
  static const int minFloor = 1;
  static const int maxFloor = 99;
  static const int maxEntryCodeLength = 50;

  /// Kiểm tra số phòng hợp lệ
  static bool isValidRoomNumber(String number) {
    if (number.isEmpty) return false;
    final parsed = int.tryParse(number);
    return parsed != null && parsed >= minRoomNumber && parsed <= maxRoomNumber;
  }

  /// Kiểm tra tầng hợp lệ
  static bool isValidFloor(String floor) {
    if (floor.isEmpty) return false;
    final parsed = int.tryParse(floor);
    return parsed != null && parsed >= minFloor && parsed <= maxFloor;
  }

  /// Kiểm tra Entry Code hợp lệ
  static bool isValidEntryCode(String? code) {
    if (code == null || code.isEmpty) return true;
    return code.length <= maxEntryCodeLength;
  }

  // ==================== DEFAULT VALUES ====================
  static const String defaultState = 'AVAILABLE';
  static const List<String> stateOptions = [
    'AVAILABLE',
    'OCCUPIED',
    'MAINTENANCE',
    'DIRTY',
  ];

  // ==================== UI CONSTANTS ====================
  // Spacing
  static const double cardPadding = 16.0;
  static const double cardSpacing = 12.0;
  static const double gridSpacing = 16.0;

  // Breakpoints
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1200;

  // Card dimensions
  static const double cardHeight = 280.0;
  static const double cardBorderRadius = 12.0;

  // Dialog
  static const double dialogWidth = 500.0;
  static const double dialogPadding = 24.0;
  static const double fieldSpacing = 16.0;

  // Button
  static const double buttonHeight = 48.0;
  static const double buttonBorderRadius = 8.0;

  // ==================== TEXTS ====================
  static const String appTitle = 'Quản lý Phòng';
  static const String labelRoomNumber = 'Số phòng';
  static const String labelFloor = 'Tầng';
  static const String labelState = 'Trạng thái';
  static const String labelEntryCode = 'Mã vào';
  static const String labelRoomType = 'Loại phòng';
  static const String labelHotel = 'Khách sạn';

  static const String msgCreateSuccess = 'Tạo phòng thành công';
  static const String msgUpdateSuccess = 'Cập nhật phòng thành công';
  static const String msgDeleteSuccess = 'Xóa phòng thành công';
  static const String msgLoadingRooms = 'Đang tải danh sách phòng...';
  static const String msgNoRooms = 'Không có phòng nào';
  static const String msgErrorLoadRooms = 'Lỗi khi tải danh sách phòng';

  static const String btnCreate = 'Tạo phòng mới';
  static const String btnEdit = 'Chỉnh sửa';
  static const String btnDelete = 'Xóa';
  static const String btnView = 'Xem';
  static const String btnSave = 'Lưu';
  static const String btnCancel = 'Hủy';

  static const String msgConfirmDeleteTitle = 'Xóa phòng';
  static const String msgConfirmDeleteContent =
      'Bạn có chắc muốn xóa phòng số {roomNumber} không?';
  static const String msgRequiredField = 'Trường này là bắt buộc';
  static const String msgInvalidRoomNumber = 'Số phòng không hợp lệ';
  static const String msgInvalidFloor = 'Tầng không hợp lệ';

  // ==================== HELPERS ====================
  /// Tính số cột dựa trên chiều rộng màn hình
  static int getColumnCount(double screenWidth) {
    if (screenWidth < mobileBreakpoint) {
      return 1;
    } else if (screenWidth < tabletBreakpoint) {
      return 2;
    } else {
      return 3;
    }
  }
}
