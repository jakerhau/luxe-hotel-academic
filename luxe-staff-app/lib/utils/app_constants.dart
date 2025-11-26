// ============================================
// LUXE STAFF APP - Application Constants
// ============================================

class AppConstants {
  // API Configuration
  static const String apiBaseUrl = 'http://localhost:8088/api';
  static const Duration apiTimeout = Duration(seconds: 30);

  // Hotel Status
  static const String hotelStatusActive = 'ACTIVE';
  static const String hotelStatusInactive = 'INACTIVE';
  static const String hotelStatusDeleted = 'DELETED';

  // Hotel Default Values
  static const String defaultTimezone = 'Asia/Ho_Chi_Minh';
  static const String defaultCurrency = 'VND';
  static const int defaultVAT = 10;
  static const int defaultServiceCharge = 5;

  // Pagination
  static const int defaultPageSize = 10;
  static const int defaultMaxPageSize = 100;

  // Validation
  static const int minHotelNameLength = 2;
  static const int maxHotelNameLength = 100;
  static const int minCityNameLength = 2;
  static const int maxCityNameLength = 50;
  static const int maxDescriptionLength = 1000;

  // UI
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 8.0;
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);

  // Messages
  static const String msgLoading = 'Đang tải...';
  static const String msgEmpty = 'Không có dữ liệu';
  static const String msgError = 'Có lỗi xảy ra';
  static const String msgSuccess = '✓ Thành công';
  static const String msgFailed = '✗ Thất bại';
  static const String msgRequiredField = 'Trường này là bắt buộc';
  static const String msgInvalidInput = 'Dữ liệu đầu vào không hợp lệ';

  // Dialog Messages
  static const String msgConfirmDelete =
      'Bạn có chắc muốn xóa không? Thao tác này không thể hoàn tác.';
  static const String msgConfirmCreate = 'Tạo khách sạn mới?';
  static const String msgConfirmUpdate = 'Cập nhật thông tin khách sạn?';

  // Permissions
  static const String permViewHotels = 'VIEW_HOTELS';
  static const String permCreateHotel = 'CREATE_HOTEL';
  static const String permUpdateHotel = 'UPDATE_HOTEL';
  static const String permDeleteHotel = 'DELETE_HOTEL';
}
