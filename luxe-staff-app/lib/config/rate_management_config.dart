class RateManagementConfig {
  // Vietnamese Labels
  static const String title = 'Quản lý Giá (Rates)';
  static const String btnCreate = 'Tạo mới';
  static const String btnRefresh = 'Tải lại';
  static const String btnSave = 'Lưu';
  static const String btnCancel = 'Hủy';

  // Column Headers
  static const String colRoomType = 'Loại phòng';
  static const String colRatePlan = 'Gói giá';
  static const String colDate = 'Ngày';
  static const String colPrice = 'Giá';
  static const String colCurrency = 'Tiền tệ';
  static const String colActions = 'Hành động';

  // UI Constants
  static const double defaultPadding = 12.0;
  static const double borderRadius = 10.0;
  static const double cardElevation = 2.0;

  // Responsive Grid
  static int getGridColumns(double width) {
    if (width > 1400) return 4;
    if (width > 900) return 3;
    if (width > 500) return 2;
    return 1;
  }
}
