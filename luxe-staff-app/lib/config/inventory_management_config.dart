class InventoryManagementConfig {
  // Screen title
  static const String title = 'Quản lý Tồn kho (Inventory)';
  static const String subtitle = 'Quản lý số lượng phòng có sẵn theo ngày';

  // Column headers
  static const String colRoomType = 'Loại phòng';
  static const String colDate = 'Ngày';
  static const String colAllotment = 'Tổng số';
  static const String colAvailable = 'Còn trống';
  static const String colBooked = 'Đã đặt';
  static const String colActions = 'Thao tác';

  // Buttons
  static const String btnCreate = 'Tạo mới';
  static const String btnRefresh = 'Làm mới';
  static const String btnSave = 'Lưu';
  static const String btnCancel = 'Hủy';
  static const String btnEdit = 'Sửa';
  static const String btnDelete = 'Xóa';

  // Dialog titles
  static const String dialogCreateTitle = 'Tạo Inventory mới';
  static const String dialogEditTitle = 'Chỉnh sửa Inventory';

  // Form labels
  static const String labelRoomType = 'Loại phòng';
  static const String labelDate = 'Ngày';
  static const String labelAllotment = 'Tổng số phòng';

  // Placeholders
  static const String placeholderRoomType = 'Chọn loại phòng';
  static const String placeholderDate = 'Chọn ngày';
  static const String placeholderAllotment = 'Nhập tổng số phòng';

  // Messages
  static const String msgNoData = 'Chưa có inventory nào';
  static const String msgCreateSuccess = 'Tạo inventory thành công';
  static const String msgUpdateSuccess = 'Cập nhật inventory thành công';
  static const String msgDeleteSuccess = 'Xóa inventory thành công';
  static const String msgDeleteConfirm = 'Bạn có chắc muốn xóa inventory này?';

  // Validation messages
  static const String validationRoomTypeRequired = 'Vui lòng chọn loại phòng';
  static const String validationDateRequired = 'Vui lòng chọn ngày';
  static const String validationAllotmentRequired =
      'Vui lòng nhập tổng số phòng';
  static const String validationAllotmentMin = 'Tổng số phòng phải >= 0';
  static const String validationAllotmentMax = 'Tổng số phòng phải <= 999';

  // Search
  static const String searchHint = 'Tìm kiếm theo loại phòng hoặc ngày...';
}
