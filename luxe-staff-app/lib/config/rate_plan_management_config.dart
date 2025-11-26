// ============================================
// Rate Plan Management Configuration
// ============================================

class RatePlanManagementConfig {
  static const double defaultPadding = 12.0;
  static const double borderRadius = 10.0;
  static const double cardElevation = 2.0;

  // Labels
  static const String title = 'Quản lý Gói giá (Rate Plans)';
  static const String btnCreate = 'Tạo mới';
  static const String btnRefresh = 'Làm mới';
  static const String btnSave = 'Lưu';
  static const String btnCancel = 'Hủy';

  // Table headers
  static const String colCode = 'Mã gói';
  static const String colName = 'Tên gói';
  static const String colPolicy = 'Chính sách';
  static const String colActions = 'Hành động';

  // Helpers
  static int getGridColumns(double width) {
    if (width < 600) return 1;
    if (width < 1200) return 2;
    return 3;
  }
}
