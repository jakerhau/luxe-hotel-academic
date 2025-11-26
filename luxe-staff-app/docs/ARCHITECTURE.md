// ============================================
// LUXE STAFF APP - Architecture & Principles
// ============================================

# KIẾN TRÚC VÀ NGUYÊN TẮC THIẾT KẾ

## 1. NGUYÊN TẮC SOLID

### S - Single Responsibility Principle (SRP)
Mỗi class chỉ có một trách nhiệm duy nhất:

- **HotelManagementConfig** - Chỉ quản lý configuration
- **HotelImageService** - Chỉ xử lý image loading
- **HotelDetailDialog** - Chỉ hiển thị chi tiết khách sạn
- **HotelFormDialog** - Chỉ quản lý form tạo/sửa
- **HotelManagementScreen** - Chỉ là main screen wrapper
- **Hotel** model - Chỉ đại diện dữ liệu

### O - Open/Closed Principle
- Config file dễ mở rộng mà không cần sửa code hiện tại
- Image service có thể mở rộng thêm fallback strategies
- Dialog có thể tái sử dụng với Hotel model khác

### L - Liskov Substitution Principle
- Các dialog có thể thay thế nhau trong context
- ImageService tuân thủ giao diện consistent

### I - Interface Segregation Principle
- Config helper classes (HotelImageConfig, FormValidationConfig, DialogConfig) chỉ export những gì cần

### D - Dependency Inversion Principle
- Screen không depend trực tiếp vào dialog implementation
- Dialog không depend vào screen logic
- Sử dụng callback/Navigator.pop để communication

## 2. NGUYÊN TẮC DRY (Don't Repeat Yourself)

### Configuration Centralization
```dart
// ❌ BEFORE: Hardcoded values tại nhiều nơi
'VAT (Giá trị gia tăng)' → 'vat'
borderRadius: 8
paddingMedium: 16

// ✅ AFTER: Tập trung tại HotelManagementConfig
HotelManagementConfig.getTaxLabel('vat')
HotelManagementConfig.borderRadius
HotelManagementConfig.paddingMedium
```

### Reusable Services
```dart
// Image loading logic được centralize
HotelImageService.loadImage()
// Có thể dùng ở nhiều nơi mà không duplicate code
```

### Tax Configuration Labels
```dart
// ❌ BEFORE: Hardcoded tại nhiều dialog
'vat': 'VAT',
'serviceTax': 'Service Tax'

// ✅ AFTER: Tập trung tại config
HotelManagementConfig.taxConfigLabels
HotelManagementConfig.getTaxLabel(key)
```

## 3. NGUYÊN TẮC YAGNI (You Aren't Gonna Need It)

### Chỉ implement những gì cần
- ✅ Tax configuration fields thực tế dùng
- ✅ Image loading với fallback (thực tế có thể fail)
- ❌ Không thêm advanced features như analytics, caching
- ❌ Không thêm overly generic abstractions

### Minimal Config
- Chỉ những constants thực tế sử dụng
- Validation rules chỉ cho field cần validate
- Helper methods chỉ cho use case hiện tại

## 4. MODULE STRUCTURE

### Config Layer
```
lib/config/
└── hotel_management_config.dart
    ├── HotelManagementConfig (main config)
    ├── DialogConfig (dialog sizing)
    ├── FormValidationConfig (validation)
    └── ImageConfig (image sizing)
```

### Service Layer
```
lib/services/
├── hotel_service.dart (API operations)
├── api_client.dart (HTTP client)
└── hotel_image_service.dart (image handling)
```

### Widget/Dialog Layer
```
lib/widgets/
├── hotel_detail_dialog.dart (read-only detail view)
├── hotel_form_dialog.dart (create/edit form)
└── custom_widgets.dart (reusable components)
```

### Screen Layer
```
lib/screens/it/
└── hotel_management_screen.dart (main orchestrator)
```

## 5. DATA FLOW

```
┌─────────────────────────────────────────────────┐
│ Hotel Management Screen (Orchestrator)          │
├─────────────────────────────────────────────────┤
│ - Watches hotelsProvider (Riverpod)             │
│ - Renders list/table based on screen size       │
│ - Opens dialogs for CRUD                        │
└─────────────────────────────────────────────────┘
                    ↓
        ┌───────────┴───────────┐
        ↓                       ↓
┌─────────────────┐    ┌──────────────────────┐
│ Detail Dialog   │    │ Form Dialog          │
├─────────────────┤    ├──────────────────────┤
│ - Read-only     │    │ - Create/Edit        │
│ - HotelDetail   │    │ - Uses Config        │
│ - Show Image    │    │ - Validates Form     │
│ - Tax Labels    │    │ - Returns Hotel      │
└─────────────────┘    └──────────────────────┘
        ↓                       ↓
    Display              Returns Hotel object
                              ↓
                    ┌──────────────────────┐
                    │ Riverpod Notifier    │
                    │ (hotelsProvider)     │
                    ├──────────────────────┤
                    │ - addHotel()         │
                    │ - updateHotel()      │
                    │ - deleteHotel()      │
                    └──────────────────────┘
                              ↓
                    ┌──────────────────────┐
                    │ Hotel Service        │
                    │ (API Layer)          │
                    └──────────────────────┘
```

## 6. TAX CONFIGURATION MAPPING

### Database → Display

```dart
// Database field names → Vietnamese labels
{
  'vat': 10,           → 'VAT (Giá trị gia tăng): 10%'
  'cityTax': 2,        → 'Thuế thành phố: 2%'
  'serviceTax': 5,     → 'Thuế dịch vụ: 5%'
  'environmentalTax': 0 → 'Thuế môi trường: 0%'
  'tourismTax': 0      → 'Thuế du lịch: 0%'
}
```

### Configuration
```dart
// HotelManagementConfig.taxConfigLabels
static const Map<String, String> taxConfigLabels = {
  'vat': 'VAT (Giá trị gia tăng)',
  'cityTax': 'Thuế thành phố',
  'serviceTax': 'Thuế dịch vụ',
  'environmentalTax': 'Thuế môi trường',
  'tourismTax': 'Thuế du lịch',
};
```

### Sử dụng
```dart
// Trong HotelDetailDialog
final label = HotelManagementConfig.getTaxLabel(entry.key);
// Displays: 'VAT (Giá trị gia tăng)' instead of 'vat'
```

## 7. IMAGE HANDLING

### Three-Level Fallback
```
1. Network Image (from URL)
   ↓ (fail)
2. Asset Image ('assets/image-not-found.jpg')
   ↓ (fail)
3. Icon Placeholder (Icons.image_not_supported)
   ↓ (always displays)
```

### Implementation
```dart
HotelImageService.loadImage(
  imageUrl: hotel.coverImage,
  height: 200,
  width: double.infinity,
)
```

## 8. RESPONSIVE DESIGN

### Breakpoints
```dart
mobile:   < 600px (single column, stacked fields)
tablet:   600-1024px (2 columns)
desktop:  ≥ 1024px (3+ columns)
```

### Configuration
```dart
static const int mobileBreakpoint = 600;
static const int tabletBreakpoint = 1024;
```

## 9. FORM VALIDATION

### Centralized Rules
```dart
// HotelManagementConfig
isValidHotelName(name)      // checks length 2-100
isValidCity(city)           // checks length 2-50
getHotelNameErrorMessage()  // returns localized message
getCityErrorMessage()       // returns localized message
```

### Usage in Form
```dart
if (!HotelManagementConfig.isValidHotelName(_nameCtrl.text)) {
  _showError(HotelManagementConfig.getHotelNameErrorMessage());
  return false;
}
```

## 10. BEST PRACTICES APPLIED

✅ Single file = Single responsibility
✅ Config centralized = Easy to maintain
✅ Services separated = Easy to test
✅ Dialogs reusable = DRY principle
✅ Image service abstracted = Decoupled
✅ Tax labels mapped = User-friendly
✅ Form validation centralized = Consistency
✅ Responsive breakpoints = Cross-device support
✅ No premature optimization = YAGNI principle
✅ Clear naming = Self-documenting code

## 11. EXTENSION POINTS

### Future Enhancements (without breaking current code)

1. **Search/Filter**
   - Add to HotelManagementConfig
   - Update screen list logic

2. **Export to CSV**
   - Add method to HotelService
   - Call from screen

3. **Advanced Caching**
   - Wrap HotelImageService with cache layer
   - No changes to callers

4. **Analytics**
   - Add to HotelManagementConfig
   - Call tracking methods from screen

5. **Internationalization**
   - Extract strings to i18n config
   - Replace hardcoded Vietnamese
