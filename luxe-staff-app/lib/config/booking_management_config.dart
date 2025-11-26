class BookingManagementConfig {
  // Screen title
  static const String title = 'Quản lý Booking';
  static const String subtitle = 'Xem danh sách đặt phòng';

  // Tab labels
  static const String tabArrivals = 'Check-in hôm nay';
  static const String tabInHouse = 'Đang ở';
  static const String tabDepartures = 'Check-out hôm nay';
  static const String tabSearch = 'Tìm kiếm';

  // Column headers
  static const String colBookingCode = 'Mã booking';
  static const String colHotel = 'Khách sạn';
  static const String colRoomType = 'Loại phòng';
  static const String colRatePlan = 'Rate Plan';
  static const String colPackage = 'Package';
  static const String colQty = 'SL';
  static const String colState = 'Trạng thái';
  static const String colCheckin = 'Ngày đến';
  static const String colCheckout = 'Ngày đi';
  static const String colNights = 'Số đêm';
  static const String colTotalPrice = 'Tổng tiền';
  static const String colActions = 'Thao tác';

  // Buttons
  static const String btnRefresh = 'Làm mới';
  static const String btnViewDetails = 'Xem chi tiết';
  static const String btnSearch = 'Tìm kiếm';
  static const String btnClose = 'Đóng';

  // Messages
  static const String msgNoArrivals = 'Không có khách check-in hôm nay';
  static const String msgNoInHouse = 'Không có khách đang ở';
  static const String msgNoDepartures = 'Không có khách check-out hôm nay';
  static const String msgNoSearchResults = 'Không tìm thấy kết quả';
  static const String msgSearchPlaceholder =
      'Nhập mã booking, tên khách, hoặc SĐT...';

  // Dialog titles
  static const String dialogTitle = 'Chi tiết Booking';

  // Detail labels
  static const String labelBookingCode = 'Mã booking';
  static const String labelHotelName = 'Khách sạn';
  static const String labelRoomType = 'Loại phòng';
  static const String labelRatePlan = 'Rate Plan';
  static const String labelPackage = 'Package';
  static const String labelQuantity = 'Số lượng';
  static const String labelState = 'Trạng thái';
  static const String labelCheckinDate = 'Ngày check-in';
  static const String labelCheckoutDate = 'Ngày check-out';
  static const String labelNights = 'Số đêm';
  static const String labelAdults = 'Người lớn';
  static const String labelChildren = 'Trẻ em';
  static const String labelTotalPrice = 'Tổng tiền';
  static const String labelCurrency = 'Tiền tệ';
  static const String labelChannel = 'Kênh đặt';
  static const String labelGuestName = 'Tên khách';
  static const String labelGuestPhone = 'SĐT khách';
  static const String labelGuestEmail = 'Email khách';

  // State labels (already in model, but keep here for reference)
  static const Map<String, String> stateLabels = {
    'RESERVED': 'Đã đặt',
    'CHECKED_IN': 'Đang ở',
    'CHECKED_OUT': 'Đã trả phòng',
    'CANCELLED': 'Đã hủy',
    'CONFIRMED': 'Đã xác nhận',
    'PENDING': 'Chờ xử lý',
  };
}
