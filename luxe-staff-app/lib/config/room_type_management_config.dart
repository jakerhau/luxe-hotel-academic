// ============================================
// LUXE STAFF APP - Room Type Management Config
// Centralized configuration for Room Type screen
// ============================================

class RoomTypeManagementConfig {
  // Validation rules
  static const int minNameLength = 2;
  static const int maxNameLength = 100;
  static const int minCapacity = 1;
  static const int maxCapacity = 10;
  static const int maxDescriptionLength = 500;
  static const int maxAmenitiesCount = 20;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultSpacing = 8.0;
  static const double cardElevation = 2.0;
  static const double borderRadius = 8.0;

  // Grid layout
  static const double minWidth = 300;
  static const double maxWidth = 450;

  // Breakpoints for responsive design
  static const double breakpointPhone = 600;
  static const double breakpointTablet = 1200;
  static const double breakpointDesktop = 1920;

  // Messages in Vietnamese
  static const String msgLoading = 'Đang tải...';
  static const String msgEmpty = 'Không có loại phòng';
  static const String msgError = 'Có lỗi xảy ra';
  static const String msgSuccess = '✓ Thành công';
  static const String msgCreateSuccess = 'Tạo loại phòng thành công';
  static const String msgUpdateSuccess = 'Cập nhật loại phòng thành công';
  static const String msgDeleteSuccess = 'Xóa loại phòng thành công';
  static const String msgDeleteFailed = 'Không thể xóa loại phòng';
  static const String msgConfirmDelete =
      'Bạn có chắc muốn xóa loại phòng này không?\nThao tác này không thể hoàn tác.';

  // Form labels
  static const String labelCode = 'Mã loại phòng';
  static const String labelName = 'Tên loại phòng';
  static const String labelCapacity = 'Sức chứa (người)';
  static const String labelDescription = 'Mô tả';
  static const String labelAmenities = 'Tiện ích (mỗi dòng 1 tiện ích)';
  static const String labelCreatedDate = 'Ngày tạo';

  // Form hints
  static const String hintName = 'Vd: Deluxe Room, Superior Room';
  static const String hintCapacity = 'Số người tối đa (1-10)';
  static const String hintDescription = 'Mô tả chi tiết về loại phòng';
  static const String hintAmenities = 'WiFi\nTV\nAir Conditioning\nMini Bar';

  // Validation messages
  static const String msgNameRequired = 'Tên loại phòng là bắt buộc';
  static const String msgNameTooShort =
      'Tên phải có ít nhất $minNameLength ký tự';
  static const String msgNameTooLong =
      'Tên không được vượt quá $maxNameLength ký tự';
  static const String msgCapacityInvalid =
      'Sức chứa phải từ $minCapacity đến $maxCapacity';
  static const String msgDescriptionTooLong =
      'Mô tả không được vượt quá $maxDescriptionLength ký tự';

  // Button labels
  static const String btnCreate = 'Tạo loại phòng mới';
  static const String btnAdd = 'Thêm';
  static const String btnUpdate = 'Cập nhật';
  static const String btnDelete = 'Xóa';
  static const String btnCancel = 'Hủy';
  static const String btnEdit = 'Chỉnh sửa';
  static const String btnClose = 'Đóng';
  static const String btnRefresh = 'Làm mới';
  static const String btnView = 'Xem';

  // Dialog titles
  static const String titleCreate = 'Tạo loại phòng mới';
  static const String titleEdit = 'Chỉnh sửa loại phòng';
  static const String titleDetail = 'Chi tiết loại phòng';
  static const String titleConfirmDelete = 'Xác nhận xóa';

  // Helpers
  static bool isValidName(String name) {
    return name.isNotEmpty &&
        name.length >= minNameLength &&
        name.length <= maxNameLength;
  }

  static bool isValidCapacity(int capacity) {
    return capacity >= minCapacity && capacity <= maxCapacity;
  }

  static bool isValidDescription(String? desc) {
    if (desc == null) return true;
    return desc.length <= maxDescriptionLength;
  }

  static List<String> parseAmenities(String amenitiesText) {
    return amenitiesText
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  static String formatAmenities(List<String>? amenities) {
    return amenities?.join('\n') ?? '';
  }

  // Grid columns based on width
  static int getGridColumns(double width) {
    if (width < breakpointPhone) return 1;
    if (width < breakpointTablet) return 2;
    return 3;
  }

  // Capacity options for dropdown
  static const List<int> capacityOptions = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
}
