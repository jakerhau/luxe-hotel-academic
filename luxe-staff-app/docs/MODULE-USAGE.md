# HƯỚNG DẪN SỬ DỤNG MODULE MỚI

## 📁 Cấu Trúc File Mới

```
luxe-staff-app/
├── lib/
│   ├── config/
│   │   └── hotel_management_config.dart  ✨ NEW
│   ├── services/
│   │   ├── hotel_service.dart
│   │   ├── api_client.dart
│   │   └── hotel_image_service.dart      ✨ NEW
│   ├── widgets/
│   │   ├── custom_widgets.dart
│   │   ├── hotel_detail_dialog.dart      ✨ REFACTORED
│   │   └── hotel_form_dialog.dart        ✨ REFACTORED (from _HotelDialog)
│   └── screens/it/
│       └── hotel_management_screen.dart  ✨ REFACTORED
```

## 🔧 Các Thay Đổi Chính

### 1. Configuration Centralization

**Trước:**
```dart
// Hardcoded ở nhiều nơi
const maxDialogWidth = 600;
const imageHeight = 200;
'VAT (Giá trị gia tăng)' // hardcoded label
```

**Sau:**
```dart
// Tập trung tại HotelManagementConfig
HotelManagementConfig.maxDialogWidth    // 600
HotelManagementConfig.imagePreviewHeight // 200
HotelManagementConfig.getTaxLabel('vat') // 'VAT (Giá trị gia tăng)'
```

### 2. Image Service Abstraction

**Trước:**
```dart
// Code lặp lại trong nhiều widget
Image.network(
  url,
  errorBuilder: (_, __, ___) => Image.asset(...),
)
```

**Sau:**
```dart
// Single source of truth
HotelImageService.loadImage(
  imageUrl: hotel.coverImage,
  height: 200,
  width: double.infinity,
)
```

### 3. Dialog Separation

**Trước:**
```dart
// Một dialog class 800+ lines
class _HotelDialog extends StatefulWidget { /* ... */ }
class _HotelDialogState extends State<_HotelDialog> { /* ... */ }
```

**Sau:**
```dart
// Tách thành 2 dialog độc lập
class HotelDetailDialog extends StatelessWidget { /* read-only */ }
class HotelFormDialog extends StatefulWidget { /* create/edit */ }
```

### 4. Tax Configuration Mapping

**Trước:**
```dart
// Hiển thị tên database
'vat': 10
'cityTax': 2
'serviceTax': 5
```

**Sau:**
```dart
// Hiển thị tên Vietnamese
VAT (Giá trị gia tăng): 10%
Thuế thành phố: 2%
Thuế dịch vụ: 5%
```

## 📋 Sử Dụng Config

### Lấy Tax Label

```dart
// Trong HotelDetailDialog
final label = HotelManagementConfig.getTaxLabel('vat');
print(label); // 'VAT (Giá trị gia tăng)'
```

### Validate Form

```dart
// Validate hotel name
if (!HotelManagementConfig.isValidHotelName(name)) {
  showError(HotelManagementConfig.getHotelNameErrorMessage());
}

// Get default value
final defaultVat = HotelManagementConfig.getDefaultTaxValue('vat');
```

### Access Constant

```dart
// Responsive breakpoints
if (width < HotelManagementConfig.mobileBreakpoint) {
  // Mobile layout
}

// Spacing
const padding = HotelManagementConfig.paddingMedium; // 16.0

// Border radius
BorderRadius.circular(HotelManagementConfig.borderRadius) // 8.0
```

## 🖼️ Sử Dụng Image Service

### Cách 1: Với fallback mặc định

```dart
HotelImageService.loadImage(
  imageUrl: hotel.coverImage,
  height: 200,
  width: double.infinity,
)
```

Chuỗi fallback tự động:
1. Network image (URL)
2. Asset image (assets/image-not-found.jpg)
3. Icon placeholder (always works)

### Cách 2: Với custom styling

```dart
HotelImageService.loadImage(
  imageUrl: hotel.coverImage,
  height: 300,
  width: 400,
  fit: BoxFit.contain,
  borderRadius: BorderRadius.circular(16),
)
```

### Cách 3: Lấy optimal size

```dart
final size = HotelImageService.getOptimalImageSize(
  containerWidth: 500,
  containerHeight: 600,
  aspectRatio: 16 / 9, // 1.77
);
// Returns: Size(500, 282)
```

## 🎯 Dialog Usage

### Detail Dialog (Read-only)

```dart
showDialog(
  context: context,
  builder: (context) => HotelDetailDialog(hotel: hotel),
);
```

Hiển thị:
- ✓ Image với fallback
- ✓ Thông tin cơ bản
- ✓ Mô tả
- ✓ Tiện ích
- ✓ **Thuế với tên Vietnamese** ← New!

### Form Dialog (Create/Edit)

```dart
final result = await showDialog<Hotel>(
  context: context,
  builder: (context) => HotelFormDialog(hotel: existingHotel),
);

if (result != null) {
  // Handle result
}
```

Tính năng:
- ✓ Responsive form (mobile/desktop)
- ✓ **Tax fields sử dụng config** ← New!
- ✓ Form validation
- ✓ Returns modified Hotel object

## 🔄 State Management Integration

```dart
// Trong screen
final result = await showDialog<Hotel>(
  context: context,
  builder: (_) => HotelFormDialog(hotel: hotel),
);

if (result != null) {
  // Pass to Riverpod notifier
  await ref.read(hotelsProvider.notifier).updateHotel(result);
}
```

## 🛡️ Validation

### Custom Validation

```dart
// Validate name
if (!FormValidationConfig.validateHotelName(_nameCtrl.text) != null) {
  print('Invalid name');
}

// Validate city
final error = FormValidationConfig.validateCity(_cityCtrl.text);
if (error != null) {
  showError(error);
}
```

### Validation Rules

```dart
HotelManagementConfig.minHotelNameLength    // 2
HotelManagementConfig.maxHotelNameLength    // 100
HotelManagementConfig.minCityLength         // 2
HotelManagementConfig.maxCityLength         // 50
```

## 📱 Responsive Behavior

### Mobile (< 600px)
```dart
// Single column layout
Column(
  children: [
    // fields stacked vertically
  ]
)
```

### Desktop (≥ 600px)
```dart
// Multi-column layout
Row(
  children: [
    Expanded(child: field1),
    Expanded(child: field2),
  ]
)
```

Config usage:
```dart
final isMobile = width < HotelManagementConfig.mobileBreakpoint;
```

## 🎨 Theming Integration

Config imports từ AppTheme:
```dart
import '../../utils/app_theme.dart';

// Use colors
AppTheme.primaryColor
AppTheme.successColor
AppTheme.errorColor

// Use text styles
AppTheme.headingMedium
AppTheme.bodyMedium
AppTheme.caption
```

## 📝 Constants Reference

### Dialog Sizing
```dart
maxDialogWidth: 600
dialogHeightPercentage: 0.8
```

### Image Sizing
```dart
imagePreviewHeight: 200
imageAspectRatio: 16 / 9
fallbackImagePath: 'assets/image-not-found.jpg'
```

### Spacing
```dart
paddingSmall: 8
paddingMedium: 16
paddingLarge: 24
```

### Border
```dart
borderRadius: 8
```

### API
```dart
timeout: Duration(seconds: 30)
```

## 🧪 Testing Examples

### Test Tax Label Mapping

```dart
test('Tax label maps correctly', () {
  expect(
    HotelManagementConfig.getTaxLabel('vat'),
    'VAT (Giá trị gia tăng)'
  );
});
```

### Test Validation

```dart
test('Hotel name validation', () {
  expect(
    HotelManagementConfig.isValidHotelName('A'),
    false // too short
  );
  expect(
    HotelManagementConfig.isValidHotelName('Luxe Hotel'),
    true
  );
});
```

## 🚀 Migration from Old Code

Nếu bạn có code cũ sử dụng hardcoded values:

```dart
// ❌ Old
const taxLabel = 'vat';
Image.network(url, errorBuilder: ...);
'thông tin cơ bản'

// ✅ New
HotelManagementConfig.getTaxLabel('vat')
HotelImageService.loadImage(imageUrl: url)
// Move to HotelManagementConfig if constant
```

## ⚠️ Gotchas

1. **Tax Controllers**: HotelFormDialog tạo tự động từ config
   - Không hardcode 'vat', 'serviceTax' nữa
   - Dùng keys từ `HotelManagementConfig.defaultTaxValues`

2. **Image Fallback**: Chắc chắn `assets/image-not-found.jpg` tồn tại
   - Nếu không, sẽ hiển thị icon placeholder

3. **Dialog Sizing**: Sử dụng `DialogConfig.getMaxWidth()`
   - Tự động responsive dựa trên screen width

4. **Validation**: Luôn gọi từ `FormValidationConfig`
   - Giữ validation logic nhất quán

## 📚 Related Documentation

- [ARCHITECTURE.md](./ARCHITECTURE.md) - Design principles
- [HOTEL-MANAGEMENT-README.md](./HOTEL-MANAGEMENT-README.md) - Features
- [QUICK-START.md](./QUICK-START.md) - Quick reference
