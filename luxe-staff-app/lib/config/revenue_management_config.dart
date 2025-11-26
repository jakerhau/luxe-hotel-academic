class RevenueManagementConfig {
  // Screen title
  static const String title = 'Revenue Calendar';
  static const String subtitle = 'Quản lý giá và tồn kho theo lịch';

  // Column headers
  static const String colDate = 'Ngày';
  static const String colRoomType = 'Loại phòng';
  static const String colRate = 'Giá';
  static const String colInventory = 'Tồn kho';
  static const String colAvailable = 'Còn trống';
  static const String colBooked = 'Đã đặt';
  static const String colMinLos = 'Min LOS';
  static const String colMaxLos = 'Max LOS';
  static const String colCta = 'CTA';
  static const String colCtd = 'CTD';

  // Buttons
  static const String btnRefresh = 'Làm mới';
  static const String btnUpdate = 'Cập nhật';
  static const String btnSave = 'Lưu';
  static const String btnCancel = 'Hủy';
  static const String btnSelectDates = 'Chọn khoảng ngày';

  // Dialog titles
  static const String dialogUpdateTitle = 'Cập nhật Revenue';
  static const String dialogDateRangeTitle = 'Chọn khoảng thời gian';

  // Form labels
  static const String labelStartDate = 'Ngày bắt đầu';
  static const String labelEndDate = 'Ngày kết thúc';
  static const String labelRate = 'Giá';
  static const String labelInventory = 'Tồn kho';
  static const String labelMinLos = 'Min LOS (1-30)';
  static const String labelMaxLos = 'Max LOS (1-30)';
  static const String labelCta = 'Close to Arrival';
  static const String labelCtd = 'Close to Departure';
  static const String labelScope = 'Phạm vi';

  // Placeholders
  static const String placeholderRate = 'Nhập giá';
  static const String placeholderInventory = 'Nhập tồn kho';
  static const String placeholderMinLos = 'Min (1-30)';
  static const String placeholderMaxLos = 'Max (1-30)';

  // Messages
  static const String msgNoData = 'Chưa có dữ liệu';
  static const String msgUpdateSuccess = 'Cập nhật revenue thành công';
  static const String msgLoadError = 'Lỗi khi tải dữ liệu';
  static const String msgUpdateError = 'Lỗi khi cập nhật';

  // Validation messages
  static const String validationStartDateRequired =
      'Vui lòng chọn ngày bắt đầu';
  static const String validationEndDateRequired = 'Vui lòng chọn ngày kết thúc';
  static const String validationEndDateAfterStart =
      'Ngày kết thúc phải sau ngày bắt đầu';
  static const String validationRateMin = 'Giá phải >= 0';
  static const String validationInventoryMin = 'Tồn kho phải >= 0';
  static const String validationLosRange = 'LOS phải từ 1-30';
  static const String validationMinLosLessMax = 'Min LOS phải <= Max LOS';

  // Weekdays
  static const List<String> weekdays = [
    'T2',
    'T3',
    'T4',
    'T5',
    'T6',
    'T7',
    'CN',
  ];
  static const List<String> weekdaysFull = [
    'Thứ 2',
    'Thứ 3',
    'Thứ 4',
    'Thứ 5',
    'Thứ 6',
    'Thứ 7',
    'Chủ nhật',
  ];

  // Scopes
  static const String scopeAll = 'ALL';
  static const String scopeDirect = 'DIRECT';
  static const String scopeOta = 'OTA';

  static const List<String> scopes = [scopeAll, scopeDirect, scopeOta];
}
