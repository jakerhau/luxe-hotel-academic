# Check-out Card Verification Feature

## 📋 Overview
Enhanced the check-out screen with comprehensive card verification logic that validates if a returned card matches the booking's assigned rooms.

## ✨ Features

### 1. **Card Reading Process**
1. User clicks "Đọc thẻ để xác minh" button
2. P2P service reads the card (gets card_code written during check-in)
3. System searches database for card with matching card_code

### 2. **Card Not Found Scenario** ❌
If the card is not found in the database:
- Shows **"Thẻ chưa được thiết lập"** dialog (orange warning icon)
- Message: "Thẻ này chưa được thiết lập trên hệ thống"
- Suggests using a different card or setting up through check-in
- **No setup option** (unlike check-in which has setup button)
- User must close dialog and use correct card

### 3. **Card Found - Verification** ✓
If the card is found:
- Retrieves `entry_code` from database card
- Compares with `entry_code` of assigned rooms for the booking
- Shows result dialog with:
  - **Match (✓ green)**: "Thẻ hợp lệ" with matched room number
  - **No Match (✗ red)**: "Thẻ không khớp" with displayed entry code on card

### 4. **Result Dialog** 📄

#### Success Case (Match)
```
Title:    ✓ Thẻ hợp lệ
Content:  Entry code trên thẻ khớp với phòng 201
```
- Automatically sets `cardReturned = true`
- User can proceed to check-out

#### Failure Case (No Match)
```
Title:    ✗ Thẻ không khớp
Content:  Entry code trên thẻ không khớp với bất kỳ phòng nào...
          Entry code trên thẻ: E201
```
- Does NOT set `cardReturned = true`
- User must handle manually

## 🔧 Technical Implementation

### Backend Endpoints

**1. GET /api/pms/cards/by-code**
```java
@GetMapping("/by-code")
Parameters:
  - hotelId: Long (required)
  - cardCode: String (required)
  
Response:
  {
    "status": 200,
    "message": "Card found",
    "result": {
      "id": 1,
      "cardCode": "UUID-xxxx",
      "entryCode": "E201",
      "state": "ACTIVE",
      "expired": null,
      "note": "Created during check-in"
    }
  }
```

### Flutter Implementation

**CardService Methods**
```dart
// Get card by card code (returns null if not found)
Future<Map<String, dynamic>?> getCardByCode(
  int hotelId,
  String cardCode
)

// Usage in check-out
final card = await _cardService.getCardByCode(hotelId, cardCode);
if (card == null) {
  // Show "card not found" dialog
} else {
  // Verify entry code
}
```

**Check-out Screen Logic**
```dart
Future<void> _readCard() {
  1. Read card -> get cardCodeFromCard
  2. Search database -> _cardService.getCardByCode()
  3a. If null -> Show "card not set up" warning
  3b. If found -> Compare entry_code with rooms
  4. Show result dialog
  5. Auto-set cardReturned = true if match
}
```

## 📊 Comparison: Check-in vs Check-out

| Feature | Check-in | Check-out |
|---------|----------|-----------|
| **Card Not Found** | Show setup dialog with UUID generation | Show warning dialog (no setup) |
| **Write to Card** | Write card_code (UUID) + entry_code | Just verify, no write |
| **Database Action** | Create new Card record | Query existing Card |
| **Entry Code** | From assigned room | From assigned room |
| **Result** | Dialog confirms setup success | Dialog confirms match status |
| **Auto-return** | N/A | Auto-set cardReturned=true if match |

## 🎯 User Workflows

### Workflow 1: Valid Card Return
```
1. Click "Đọc thẻ để xác minh"
2. Place valid card
3. System shows "✓ Thẻ hợp lệ - Phòng 201"
4. cardReturned automatically set to true
5. Can proceed to check-out
```

### Workflow 2: Unregistered Card
```
1. Click "Đọc thẻ để xác minh"
2. Place unregistered card
3. System shows "Thẻ chưa được thiết lập"
4. Message suggests using different card
5. User closes dialog and tries another card
```

### Workflow 3: Wrong Card
```
1. Click "Đọc thẻ để xác minh"
2. Place card from different booking/room
3. System shows "✗ Thẻ không khớp"
4. Displays entry code on card
5. cardReturned remains false
6. User must manually resolve
```

## 🔐 Security Considerations

1. **Card Validation**: Only looks up cards registered in system
2. **Entry Code Verification**: Ensures physical card matches database record
3. **Booking Association**: Verifies card entry code matches assigned rooms
4. **No Setup in Checkout**: Prevents unauthorized card registration during checkout
5. **Hotel Scoping**: Card lookup scoped to specific hotel

## 📱 UI Components

### Read Card Button
```
📋 Quản lý thẻ từ (P2P)
[  📳 Đọc thẻ để xác minh  ]
✓ Đã đọc thẻ
```

### Card Not Found Dialog
```
╔════════════════════════════════════╗
║ ⚠️  Thẻ chưa được thiết lập         ║
║                                    ║
║ Thẻ này chưa được thiết lập trên   ║
║ hệ thống.                          ║
║                                    ║
║ Vui lòng sử dụng thẻ khác hoặc     ║
║ thiết lập từ màn hình Check-in.    ║
║                                    ║
║            [Đóng]                  ║
╚════════════════════════════════════╝
```

### Verification Success Dialog
```
╔════════════════════════════════════╗
║ ✓ Thẻ hợp lệ                       ║
║                                    ║
║ Entry code trên thẻ khớp với       ║
║ phòng 201                          ║
║                                    ║
║            [Đóng]                  ║
╚════════════════════════════════════╝
```

### Verification Failure Dialog
```
╔════════════════════════════════════╗
║ ✗ Thẻ không khớp                   ║
║                                    ║
║ Entry code trên thẻ không khớp     ║
║ với bất kỳ phòng nào của booking   ║
║ này.                               ║
║                                    ║
║ Entry code trên thẻ: E301          ║
║                                    ║
║            [Đóng]                  ║
╚════════════════════════════════════╝
```

## ✅ Testing Checklist

- [ ] Card not found shows correct warning dialog
- [ ] Warning dialog has no setup button
- [ ] Card with matching entry code shows success
- [ ] Card entry code displays on mismatch
- [ ] cardReturned auto-set to true on match
- [ ] Check-out proceeds after valid card
- [ ] Status message updates during read ("Đang đọc thẻ...")
- [ ] Error handling works (invalid cards, network issues)
- [ ] Dialog closes properly on button click

## 🚀 Integration Points

1. **BookingService**: Gets assigned rooms with entry codes
2. **CardService**: Queries card database by card_code
3. **P2PService**: Reads card from device
4. **CheckOutScreen**: Coordinates entire flow

## 📝 Error Handling

| Error | Handling |
|-------|----------|
| Card read fails | Show "⚠ Lỗi đọc thẻ" snackbar |
| Card lookup fails | Show generic error message |
| Network timeout | Handled by ApiClient with timeout |
| No assigned rooms | Can still verify but no match possible |

## 🔮 Future Enhancements

- [ ] Retry button on failed verification
- [ ] Multiple card attempts with counter
- [ ] Card blocklist for lost/damaged cards
- [ ] Manual entry code input fallback
- [ ] Verification history logging
- [ ] Multi-room card support (one card = multiple rooms)
- [ ] Card damage detection
