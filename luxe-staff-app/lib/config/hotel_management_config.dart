// ============================================
// LUXE STAFF APP - Hotel Management Configuration
// ============================================
// Configuration file for Hotel Management Screen
// Follows SOLID principles: Single Responsibility

/// Configuration for Hotel Management Screen
class HotelManagementConfig {
  /// Tax configuration labels and display names
  /// Maps database field names to Vietnamese display labels
  static const Map<String, String> taxConfigLabels = {
    'vat': 'VAT (Giá trị gia tăng)',
    'cityTax': 'Thuế thành phố',
    'serviceTax': 'Thuế dịch vụ',
    'environmentalTax': 'Thuế môi trường',
    'tourismTax': 'Thuế du lịch',
  };

  /// Default tax values
  static const Map<String, double> defaultTaxValues = {
    'vat': 10.0,
    'cityTax': 2.0,
    'serviceTax': 5.0,
    'environmentalTax': 0.0,
    'tourismTax': 0.0,
  };

  /// Tax configuration help text
  static const Map<String, String> taxConfigHelpText = {
    'vat': 'Thuế giá trị gia tăng (%)',
    'cityTax': 'Thuế đô thị (%)',
    'serviceTax': 'Thuế dịch vụ (%)',
    'environmentalTax': 'Thuế môi trường (%)',
    'tourismTax': 'Thuế du lịch (%)',
  };

  /// Status labels mapping
  static const Map<String, String> statusLabels = {
    'ACTIVE': 'Hoạt động',
    'INACTIVE': 'Không hoạt động',
    'DELETED': 'Đã xóa',
  };

  /// Form field validation rules
  static const int minHotelNameLength = 2;
  static const int maxHotelNameLength = 100;
  static const int minCityLength = 2;
  static const int maxCityLength = 50;

  /// Image configuration
  static const int imagePreviewHeight = 250;
  static const String fallbackImagePath = 'assets/image-not-found.jpg';
  static const double imageAspectRatio = 16 / 9;

  /// Dialog configuration
  static const double maxDialogWidth = 600;
  static const double dialogHeightPercentage = 0.8;

  /// Responsive breakpoints
  static const int mobileBreakpoint = 600;
  static const int tabletBreakpoint = 1024;

  /// UI spacing and sizing
  static const double paddingSmall = 8;
  static const double paddingMedium = 16;
  static const double paddingLarge = 24;
  static const double borderRadius = 8;

  /// Toast duration
  static const Duration toastDuration = Duration(seconds: 2);

  /// Pagination
  static const int itemsPerPage = 20;

  /// Format patterns
  static const String dateFormat = 'dd/MM/yyyy';
  static const String currencyFormat = 'VND';

  /// Get tax label with fallback
  static String getTaxLabel(String key) {
    return taxConfigLabels[key] ?? key;
  }

  /// Get status label in Vietnamese
  static String getStatusLabel(String status) {
    return statusLabels[status] ?? status;
  }

  /// Get tax help text
  static String getTaxHelpText(String key) {
    return taxConfigHelpText[key] ?? '';
  }

  /// Get default tax value
  static double getDefaultTaxValue(String key) {
    return defaultTaxValues[key] ?? 0.0;
  }

  /// Validate hotel name
  static bool isValidHotelName(String name) {
    return name.length >= minHotelNameLength &&
        name.length <= maxHotelNameLength;
  }

  /// Validate city
  static bool isValidCity(String city) {
    return city.length >= minCityLength && city.length <= maxCityLength;
  }

  /// Get error message for invalid hotel name
  static String getHotelNameErrorMessage() {
    return 'Tên khách sạn phải từ $minHotelNameLength đến $maxHotelNameLength ký tự';
  }

  /// Get error message for invalid city
  static String getCityErrorMessage() {
    return 'Thành phố phải từ $minCityLength đến $maxCityLength ký tự';
  }
}

/// Dialog configuration helper
class DialogConfig {
  static double getMaxWidth(double screenWidth) {
    return screenWidth < HotelManagementConfig.mobileBreakpoint
        ? screenWidth * 0.9
        : HotelManagementConfig.maxDialogWidth;
  }

  static double getMaxHeight(double screenHeight) {
    return screenHeight * HotelManagementConfig.dialogHeightPercentage;
  }
}

/// Image configuration helper
class ImageConfig {
  static double getImageHeight() {
    return HotelManagementConfig.imagePreviewHeight.toDouble();
  }

  static String getFallbackImagePath() {
    return HotelManagementConfig.fallbackImagePath;
  }

  static double getImageAspectRatio() {
    return HotelManagementConfig.imageAspectRatio;
  }
}

/// Form validation helper
class FormValidationConfig {
  static String? validateHotelName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập tên khách sạn';
    }
    if (!HotelManagementConfig.isValidHotelName(value)) {
      return HotelManagementConfig.getHotelNameErrorMessage();
    }
    return null;
  }

  static String? validateCity(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập thành phố';
    }
    if (!HotelManagementConfig.isValidCity(value)) {
      return HotelManagementConfig.getCityErrorMessage();
    }
    return null;
  }

  static String? validateNotEmpty(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập $fieldName';
    }
    return null;
  }
}
