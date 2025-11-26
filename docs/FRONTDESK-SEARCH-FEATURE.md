# FrontDesk - Booking Search Feature Enhancement

## 📋 Overview
Enhanced the booking search functionality in the FrontDesk module with date range filtering and improved detail views.

## ✨ Features Added

### 1. **Date Range Filter for Search** 🗓️
- **From Date (Từ ngày)**: Filter bookings from a specific date
- **To Date (Đến ngày)**: Filter bookings up to a specific date
- **Clear Filter**: Quick button to remove date filters
- **Live Counter**: Shows "Hiển thị X/Y booking" when filters are active

### 2. **Enhanced Booking Detail Dialog** 📄

#### Improved Layout
- **Color-coded header** based on booking state
- **Organized sections** with icons:
  - 👤 Guest Information (Thông tin khách hàng)
  - 🏨 Booking Information (Thông tin đặt phòng)
  - 💳 Payment Information (Thông tin thanh toán)

#### Quick Actions
- **Check-in button** - For RESERVED/CONFIRMED bookings
- **Check-out button** - For CHECKED_IN bookings
- Direct navigation to check-in/check-out screens from detail view

### 3. **Smart Filtering Logic** 🔍

#### Date Range Logic
```dart
// Filters bookings where:
// - Check-in date is after or equal to start date
// - Or booking spans across the start date
// - And check-in is before or equal to end date
```

#### Empty State Handling
- Shows different messages for:
  - No search keyword entered
  - No results found
  - No results after applying date filter
- Provides "Clear filter" option when no results due to filtering

## 🎯 Use Cases

### Use Case 1: Search by Guest Name with Date Range
1. Navigate to **Tìm kiếm Booking** screen
2. Enter guest name (e.g., "Nguyen Van A")
3. Click **Từ ngày** → Select start date
4. Click **Đến ngày** → Select end date
5. Press search icon or Enter
6. Results show bookings matching name within date range

### Use Case 2: View Booking Details and Quick Actions
1. Search for a booking (by code, name, or phone)
2. Click on a booking card
3. **Detailed dialog appears** with:
   - Color-coded status header
   - Organized information sections
   - Action buttons (Check-in/Check-out if applicable)
4. Click action button to navigate directly to check-in/check-out

### Use Case 3: Filter Search Results by Date
1. Perform a search (e.g., search by phone number)
2. Multiple results appear
3. Click **Từ ngày** to filter results from a specific date
4. Click **Đến ngày** to limit results to a date range
5. Counter shows how many bookings match: "Hiển thị 3/10 booking"
6. Click **X** button to clear date filters

## 📱 UI Components

### Top Bar (Search Mode)
```
┌─────────────────────────────────────────────┐
│ Tìm kiếm Booking              🔄 Refresh    │
├─────────────────────────────────────────────┤
│ 🔍 [Tìm kiếm theo mã booking...]    [🔍]    │
├─────────────────────────────────────────────┤
│ [📅 Từ: 01/11/2024] [📅 Đến: 05/11/2024] ❌│
│ Hiển thị 5/20 booking                       │
└─────────────────────────────────────────────┘
```

### Booking Detail Dialog
```
╔══════════════════════════════════════════════╗
║  📄 Booking BK001            [CHECKED_IN] ❌  ║
╠══════════════════════════════════════════════╣
║  👤 Thông tin khách hàng                     ║
║  ┌────────────────────────────────────────┐  ║
║  │ Họ tên:     Nguyen Van A               │  ║
║  │ SĐT:        0901234567                 │  ║
║  │ Email:      email@example.com          │  ║
║  └────────────────────────────────────────┘  ║
║                                              ║
║  🏨 Thông tin đặt phòng                      ║
║  ┌────────────────────────────────────────┐  ║
║  │ Loại phòng: Deluxe Double              │  ║
║  │ Rate Plan:  Standard                   │  ║
║  │ Check-in:   01/11/2024 14:00           │  ║
║  │ Check-out:  05/11/2024 12:00           │  ║
║  │ Số đêm:     4 đêm                      │  ║
║  └────────────────────────────────────────┘  ║
║                                              ║
║  💳 Thông tin thanh toán                     ║
║  ┌────────────────────────────────────────┐  ║
║  │ Tổng tiền:  4,000,000 VND              │  ║
║  └────────────────────────────────────────┘  ║
╠══════════════════════════════════════════════╣
║  [  Đóng  ]        [🔓 Check-out  ]          ║
╚══════════════════════════════════════════════╝
```

## 🔧 Technical Implementation

### State Management
```dart
DateTime? _searchStartDate;        // Start date for filtering
DateTime? _searchEndDate;          // End date for filtering
List<Booking> _filteredBookings;  // Filtered results
```

### Key Methods

#### Date Selection
- `_selectSearchStartDate()` - Pick start date
- `_selectSearchEndDate()` - Pick end date with validation
- `_clearDateFilter()` - Reset both dates

#### Filtering Logic
```dart
List<Booking> _applyFilters(List<Booking> bookings) {
  // Filters bookings by date range
  // Returns bookings within selected dates
}
```

#### Enhanced Detail View
```dart
_buildDetailSection(title, icon, children) {
  // Creates organized sections with icons
  // Returns Card widget with consistent styling
}
```

## 🎨 UI/UX Improvements

### Color Coding
- **Blue header**: RESERVED/CONFIRMED bookings
- **Green header**: CHECKED_IN bookings
- **Grey header**: CHECKED_OUT bookings
- **Red header**: CANCELLED bookings

### Icons
- 👤 Person icon for guest info
- 🏨 Hotel icon for booking info
- 💳 Payment icon for financial info
- 📅 Calendar icon for date pickers

### Responsive Design
- Dialog width: 600px (constrained for desktop)
- Max height: 700px (scrollable content)
- Touch-friendly buttons (44px minimum height)

## 📊 Filter Behavior

### Date Range Logic
| Scenario | Start Date | End Date | Result |
|----------|-----------|----------|--------|
| Only start date | Set | null | All bookings from start date onward |
| Only end date | null | Set | All bookings up to end date |
| Both set | Set | Set | Bookings within range |
| None set | null | null | All search results |

### Booking Inclusion
A booking is included if:
- Check-in >= Start Date (if set)
- Check-in <= End Date (if set)
- OR booking spans across start date

## ✅ Testing Checklist

- [ ] Search by booking code works
- [ ] Search by guest name works
- [ ] Search by phone number works
- [ ] Date range filter works correctly
- [ ] Clear filter button works
- [ ] Detail dialog shows all information
- [ ] Check-in button appears for RESERVED bookings
- [ ] Check-out button appears for CHECKED_IN bookings
- [ ] Navigation to check-in/check-out screens works
- [ ] Counter shows correct filtered count
- [ ] Empty states display appropriate messages

## 🚀 Usage Example

```dart
// Navigate to search screen
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => BookingListScreen(
      hotelId: 1,
      filterType: 'search',
    ),
  ),
);
```

## 📝 Notes

- Date pickers validate date ranges (end date can't be before start date)
- Filter counter only shows when filters are active
- Detail dialog auto-sizes based on content
- Action buttons only appear when booking state allows actions
- All dates display in Vietnamese format (dd/MM/yyyy)

## 🔮 Future Enhancements

Potential improvements:
- [ ] Add status filter dropdown
- [ ] Add sorting options (by date, price, name)
- [ ] Export search results to PDF/Excel
- [ ] Save search filters as presets
- [ ] Add advanced filters (price range, room type)
- [ ] Quick date presets (Today, This Week, This Month)
