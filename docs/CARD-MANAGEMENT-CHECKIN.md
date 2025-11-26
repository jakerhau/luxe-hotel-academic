# Card Management - Check-in Flow

## 📋 Overview
Triển khai logic toàn diện cho việc ghi thẻ từ trong quá trình check-in, bao gồm thiết lập thẻ mới và cập nhật thẻ hiện có.

## 🔄 Flow Logic

### **Main Flow: Ghi thẻ trong Check-in**

```
┌─────────────────────────────────────────────────────────┐
│  User: Bấm nút "Ghi thẻ từ" trong Check-in Screen      │
└─────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────┐
│  System: Đọc nội dung thẻ (card_code hiện tại)         │
└─────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────┐
│  System: Tìm card trong database theo card_code        │
│  API: GET /pms/cards/by-code?cardCode={code}           │
└─────────────────────────────────────────────────────────┘
                         ↓
              ┌──────────┴──────────┐
              ↓                     ↓
    ┌─────────────────┐    ┌──────────────────┐
    │  Card NOT Found │    │   Card FOUND     │
    │   (Thẻ mới)     │    │  (Thẻ đã setup)  │
    └─────────────────┘    └──────────────────┘
              ↓                     ↓
    [FLOW A: Setup Card]   [FLOW B: Update Card]
```

---

### **FLOW A: Setup Card (Thẻ mới chưa có trong hệ thống)**

```
┌─────────────────────────────────────────────────────────┐
│  Dialog: "Thẻ chưa được thiết lập trên hệ thống"       │
│  Nội dung:                                              │
│  - Card Code: {đọc được từ thẻ}                         │
│  - Entry Code: {entry code của phòng}                   │
│  - Phòng: {số phòng đang gán}                           │
│  Actions: [Hủy] [Thiết lập card]                        │
└─────────────────────────────────────────────────────────┘
                         ↓
              User chọn "Thiết lập card"
                         ↓
┌─────────────────────────────────────────────────────────┐
│  System: Tạo UUID mới (card_code mới)                  │
│  UUID Example: "a1b2c3d4-e5f6-7890-abcd-ef1234567890"  │
└─────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────┐
│  System: Ghi UUID vào thẻ                               │
│  P2P: writeMagneticCard(uuid)                          │
│  Status: "Đang thiết lập thẻ mới..."                   │
└─────────────────────────────────────────────────────────┘
                         ↓
                    Ghi thành công
                         ↓
┌─────────────────────────────────────────────────────────┐
│  System: Tạo card mới trong database                   │
│  API: POST /pms/cards/setup                             │
│  Body: {                                                │
│    hotelId: 1,                                          │
│    cardCode: "{uuid}",                                  │
│    entryCode: "{entry_code của phòng}"                  │
│  }                                                      │
└─────────────────────────────────────────────────────────┘
                         ↓
                    Tạo thành công
                         ↓
┌─────────────────────────────────────────────────────────┐
│  Dialog: "Thành công"                                  │
│  ✓ Card Code: {uuid}                                    │
│  ✓ Entry Code: {entry_code}                            │
│  ✓ Phòng: {số phòng}                                    │
│  Action: [OK]                                           │
└─────────────────────────────────────────────────────────┘
```

---

### **FLOW B: Update Card (Thẻ đã có trong hệ thống)**

```
┌─────────────────────────────────────────────────────────┐
│  System: Tìm thấy card trong database                  │
│  Card ID: {id}                                          │
│  Status: "Đang cập nhật thẻ..."                        │
└─────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────┐
│  System: Cập nhật entry_code của card                  │
│  API: PATCH /pms/cards/{cardId}/entry-code              │
│  Body: {                                                │
│    entryCode: "{entry_code của phòng}"                  │
│  }                                                      │
└─────────────────────────────────────────────────────────┘
                         ↓
                   Cập nhật thành công
                         ↓
┌─────────────────────────────────────────────────────────┐
│  System: Ghi entry_code vào thẻ                        │
│  P2P: writeMagneticCard(entryCode)                     │
└─────────────────────────────────────────────────────────┘
                         ↓
                    Ghi thành công
                         ↓
┌─────────────────────────────────────────────────────────┐
│  Dialog: "Gắn phòng thành công"                        │
│  Thẻ đã được gắn với phòng {số phòng}                  │
│  Entry Code: {entry_code}                              │
│  Action: [OK]                                           │
└─────────────────────────────────────────────────────────┘
```

---

## 🗄️ Database Schema

### **Table: cards**
```sql
CREATE TABLE cards (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    hotel_id BIGINT NOT NULL,
    card_code VARCHAR(255) NOT NULL,        -- UUID hoặc mã thẻ vật lý
    entry_code VARCHAR(255),                -- Entry code của phòng
    expired DATETIME,
    state VARCHAR(50) NOT NULL DEFAULT 'INACTIVE',
    created_at DATETIME NOT NULL,
    updated_at DATETIME,
    note TEXT,
    CONSTRAINT uk_hotel_card_code UNIQUE (hotel_id, card_code)
);
```

**Key Fields:**
- `card_code`: Mã duy nhất của thẻ (UUID được generate khi setup thẻ mới)
- `entry_code`: Mã vào phòng (được cập nhật khi gắn thẻ với phòng)
- `state`: Trạng thái thẻ (ACTIVE/INACTIVE)

---

## 🔌 API Endpoints

### **1. GET /pms/cards/by-code**
Tìm card theo card_code

**Query Parameters:**
- `hotelId`: ID của khách sạn
- `cardCode`: Mã thẻ đọc được từ thẻ vật lý

**Response (200 - Found):**
```json
{
  "code": 200,
  "message": "Card found",
  "result": {
    "id": 1,
    "cardCode": "a1b2c3d4-...",
    "entryCode": "E201",
    "state": "ACTIVE",
    "expired": null,
    "note": "Created during check-in"
  }
}
```

**Response (404 - Not Found):**
```json
{
  "code": 404,
  "message": "Card not found",
  "result": null
}
```

---

### **2. POST /pms/cards/setup**
Tạo card mới với UUID

**Request Body:**
```json
{
  "hotelId": 1,
  "cardCode": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
  "entryCode": "E201"
}
```

**Response (201):**
```json
{
  "code": 201,
  "message": "Card created successfully",
  "result": {
    "id": 5,
    "cardCode": "a1b2c3d4-...",
    "entryCode": "E201",
    "state": "ACTIVE",
    "expired": null,
    "note": "Created during check-in"
  }
}
```

---

### **3. PATCH /pms/cards/{cardId}/entry-code**
Cập nhật entry_code cho card hiện có

**Request Body:**
```json
{
  "entryCode": "E301"
}
```

**Response (200):**
```json
{
  "code": 200,
  "message": "Card entry code updated successfully",
  "result": {
    "id": 5,
    "cardCode": "a1b2c3d4-...",
    "entryCode": "E301",
    "state": "ACTIVE",
    "expired": null,
    "note": "Created during check-in"
  }
}
```

---

## 📱 Flutter Implementation

### **CardService**
```dart
class CardService {
  /// Get card by code (returns null if not found)
  Future<Map<String, dynamic>?> getCardByCode(int hotelId, String cardCode);
  
  /// Setup new card
  Future<Map<String, dynamic>> setupCard({
    required int hotelId,
    required String cardCode,
    required String entryCode,
  });
  
  /// Update entry code
  Future<Map<String, dynamic>> updateCardEntryCode({
    required int cardId,
    required String entryCode,
  });
}
```

### **Check-in Screen Logic**
```dart
// 1. Read card content
final cardCodeFromCard = await _p2pService.readMagneticCard();

// 2. Check if card exists
final existingCard = await _cardService.getCardByCode(hotelId, cardCodeFromCard);

if (existingCard == null) {
  // FLOW A: Setup new card
  await _showCardSetupDialog(cardCodeFromCard, entryCode);
} else {
  // FLOW B: Update existing card
  await _cardService.updateCardEntryCode(
    cardId: existingCard['id'],
    entryCode: entryCode,
  );
  await _p2pService.writeMagneticCard(entryCode);
}
```

---

## 🎨 UI/UX

### **Dialog 1: Thẻ chưa được thiết lập**
```
╔════════════════════════════════════════╗
║  ⚠️  Thẻ chưa được thiết lập           ║
╠════════════════════════════════════════╣
║  Thẻ này chưa có trong hệ thống.       ║
║                                        ║
║  ┌──────────────────────────────────┐  ║
║  │ Thông tin thẻ:                   │  ║
║  │ Card Code: xyz123                │  ║
║  │ Entry Code: E201                 │  ║
║  │ Phòng: 201                       │  ║
║  └──────────────────────────────────┘  ║
║                                        ║
║  Bạn có muốn thiết lập thẻ này không?  ║
║                                        ║
║  [  Hủy  ]      [🎴 Thiết lập card ]   ║
╚════════════════════════════════════════╝
```

### **Dialog 2: Thiết lập thành công**
```
╔════════════════════════════════════════╗
║  ✅  Thành công                        ║
╠════════════════════════════════════════╣
║  Thiết lập card và gắn phòng           ║
║  thành công!                           ║
║                                        ║
║  ┌──────────────────────────────────┐  ║
║  │ ✓ Card Code: a1b2c3d4-...        │  ║
║  │ ✓ Entry Code: E201               │  ║
║  │ ✓ Phòng: 201                     │  ║
║  └──────────────────────────────────┘  ║
║                                        ║
║              [  OK  ]                  ║
╚════════════════════════════════════════╝
```

### **Dialog 3: Gắn phòng thành công (thẻ đã tồn tại)**
```
╔════════════════════════════════════════╗
║  ✅  Gắn phòng thành công               ║
╠════════════════════════════════════════╣
║  Thẻ đã được gắn với phòng 201         ║
║  Entry Code: E201                      ║
║                                        ║
║              [  OK  ]                  ║
╚════════════════════════════════════════╝
```

---

## 🔐 Security & Validation

### **Validation Rules**
1. ✅ Room must have entry_code before writing card
2. ✅ P2P device must be connected
3. ✅ Room must be selected before writing card
4. ✅ Card code uniqueness per hotel (database constraint)

### **Error Handling**
- **No entry code**: Show error "Phòng chưa có Entry Code"
- **P2P not connected**: Show error "Chưa kết nối với thiết bị hỗ trợ"
- **Card write failed**: Show error with details
- **Database error**: Show error and rollback

---

## 📊 State Management

### **Card Status States**
```dart
enum CardStatus {
  notWritten,      // 'Chưa ghi thẻ'
  reading,         // 'Đang đọc thẻ...'
  notSetup,        // 'Thẻ chưa được thiết lập'
  settingUp,       // 'Đang thiết lập thẻ mới...'
  updating,        // 'Đang cập nhật thẻ...'
  success,         // 'Đã ghi thẻ thành công ✓'
  error            // 'Lỗi: {message}'
}
```

---

## 🧪 Testing Scenarios

### **Scenario 1: Thẻ mới (chưa có trong DB)**
1. Đọc thẻ → card_code: "OLD123"
2. API check → 404 Not Found
3. Dialog "Thẻ chưa được thiết lập"
4. User click "Thiết lập card"
5. Generate UUID → "a1b2c3d4-..."
6. Write UUID to card
7. Create card in DB with UUID and entry_code
8. Dialog "Thành công"

### **Scenario 2: Thẻ đã tồn tại**
1. Đọc thẻ → card_code: "a1b2c3d4-..."
2. API check → 200 Found (id: 5)
3. Update entry_code in DB (PATCH /cards/5/entry-code)
4. Write entry_code to card
5. Dialog "Gắn phòng thành công"

### **Scenario 3: Error - Phòng không có entry code**
1. Select room without entry_code
2. Click "Ghi thẻ từ"
3. Show error "Phòng chưa có Entry Code"

---

## 🚀 Deployment Steps

### **Backend**
1. ✅ Run migration: `05-create-cards-tables.sql`
2. ✅ Deploy CardController
3. ✅ Test API endpoints with Postman/Bruno

### **Frontend**
1. ✅ Add `uuid` package to pubspec.yaml
2. ✅ Run `flutter pub get`
3. ✅ Deploy CardService
4. ✅ Update CheckInScreen with new logic
5. ✅ Test full flow with P2P device

---

## 📝 Notes

### **UUID Format**
- UUID v4 (random): `a1b2c3d4-e5f6-7890-abcd-ef1234567890`
- 36 characters including hyphens
- Unique across system (collision probability: ~0%)

### **Card Lifecycle**
```
NEW → ACTIVE → INACTIVE → REVOKED
```

### **Entry Code Format**
- Pattern: `E{room_number}`
- Example: Room 201 → Entry Code "E201"

---

## 🐛 Known Issues & Solutions

| Issue | Solution |
|-------|----------|
| P2P connection timeout | Implement heartbeat mechanism ✅ |
| Duplicate card_code | Database unique constraint prevents ✅ |
| Lost UUID after write failure | Retry mechanism with same UUID |
| Card state inconsistency | Transaction rollback on error |

---

## 📞 Support

For issues or questions:
- Backend API: Check CardController logs
- Flutter: Check P2PService debug logs
- Database: Check `cards` table constraints

---

## ✅ Checklist

- [x] Backend API endpoints created
- [x] Database tables created
- [x] Flutter CardService implemented
- [x] Check-in screen updated with new logic
- [x] UUID package added
- [x] Dialog UI implemented
- [x] Error handling added
- [ ] Full flow tested with P2P device
- [ ] Documentation complete
