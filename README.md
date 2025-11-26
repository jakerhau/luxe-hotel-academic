## Mục tiêu của đề tài:
Phát triển hệ thống đặt phòng khách sạn và quản lý vòng đời lưu trú của khách tại khách sạn. Từ đặt phòng, thanh toán, check in, sử dụng các dịch vụ khi lưu trú tại khách sạn, đến check out và hậu mãi.

## Phạm vi chức năng:
- Công cụ Đặt phòng (Booking Engine): tìm kiếm --> giữ chỗ (có thời gian giới hạn) --> chọn gói dịch vụ (gói dịch vụ --> vé dịch vụ) --> đặt phòng & thanh toán (qua cổng Sepay/thanh toán tại khách sạn).
- Lưu trú: Lễ tân phát số lượng thẻ từ tương ứng cho người đặt phòng (booker), người đặt phòng phân phát lại các thành viên trong đoàn nếu có. Liên kết thẻ từ với phòng khách sạn cụ thể, thu hồi quyền hạn nếu cần thiết.
- Vé Dịch vụ (Service Ticket): danh mục dịch vụ bổ sung (extra catalog) nếu có, phát hành vé, sử dụng vé (redeem) bằng Mã QR tại điểm dịch vụ.
- Hệ thống Quản lý Khách sạn thu gọn (PMS): nhận/trả phòng (check-in/out), gán phòng, bảng kiểm kê chi tiết (folio), dọn phòng (housekeeping).
- Doanh thu/Kênh bán hàng (Revenue/Channel): giá phòng, tồn kho phòng, các quy định (thời gian lưu trú tối thiểu/tối đa, cấm nhận/trả phòng, ngừng bán trực tiếp/qua kênh OTA, tự động ngừng bán khi gần đầy). Đối với kênh tương tác với các bên OTA, nhóm sẽ dùng hình thức giả lập API hoặc tương tự vì sợ scope của đồ án sẽ vượt quá khả năng hoặc thời gian dành cho môn học này của nhóm.
- Bộ phận Hỗ trợ (Service Desk): tiếp nhận & xử lý các Yêu cầu Dịch vụ của khách khi đang lưu trú tại khách sạn.
- Hậu mãi: hóa đơn minh bạch theo vé & thành viên, đánh giá/khiếu nại.

## Đối tượng sử dụng/khai thác:
- Người đặt phòng (Booker): đại diện nhóm, duyệt chi, giới hạn chi, thanh toán, xem hóa đơn.
- Thành viên (Member): nhận/sử dụng vé đi kèm, yêu cầu mua thêm vé dịch vụ, yêu cầu hỗ trợ, xem phần chi tiêu của mình.
- Nhân viên (Staff):
	- Lễ tân (Front Desk): nhận/trả phòng, gán phòng, sử dụng vé, bảng kê chi tiết.
	- Dọn phòng (Housekeeping): Phòng bẩn → Đang dọn → Đã kiểm tra.
	- Điểm dịch vụ (Outlet): Bán/ soát vé tại các điểm dịch vụ trong khách sạn (nhà ăn, khu vui chơi, giặt ủi,...).
	- Bộ phận Hỗ trợ (Service Desk): tiếp nhận/giao việc/chuyển đổi/giải quyết các Yêu cầu Dịch vụ, quản lý thời gian cam kết.
	- Quản lý/Doanh thu (Manager/Revenue): quản lý giá/tồn kho/quy định, ngừng bán, danh mục vé dịch vụ, các gói, báo cáo.
	- Bộ phận IT: quản lý người dùng/quyền hạn, cấu hình cổng thanh toán Sepay, chính sách, xem nhật ký kiểm toán (audit viewer).

## Công nghệ sử dụng dự kiến
- Front-end: Flutter.
- Back-end: Spring Boot.
- CSDL: PostgreSQL.
- CSDL đệm: Redis.
- Dịch vụ lưu trữ (nếu có): AWS S3.
- Sản phẩm đầu ra:
	- Web đặt phòng và Android Mobile App dành cho khách lưu trú.
	- Android Mobile App và Windows Desktop App dành cho nhân viên khách sạn.

## Quick Start

Source code đã bao gồm file .env và có thể không cần cấu hình thủ công gì them.

### Backend (Spring Boot + Docker)
- Có thể chạy thông qua Docker Compose, Intellij hoặc Maven CLI.

### Staff App (Flutter - Multi-platform)
```bash
# Windows Desktop
.\run-app-staff-dev.bat

# Android (qua emulator hoặc device)
cd luxe-staff-app
flutter run

# Build APK
flutter build apk --release
```

### Guest App (Flutter)
```bash
# Development mode
.\run-app-guest-dev.bat

# Production mode
.\run-app-guest.bat

# Build Android
.\build-app-guest-android.bat
```

### Guest Web (Next.js/React)
```bash
cd luxe-guest-web
npm install
npm run dev
```

## Cấu trúc Dự án

```
luxe-hotel-academic/
├── luxe-backend/              # Spring Boot REST API
│   ├── src/main/java/         # Source code Java
│   ├── init-db/               # SQL initialization scripts
│   ├── docker-compose.*.yml   # Docker configurations
│   └── logs/                  # Application logs
│
├── luxe-staff-app/            # Flutter Staff Application
│   ├── lib/
│   │   ├── models/            # Data models
│   │   ├── services/          # API services, P2P service
│   │   ├── screens/           # UI screens
│   │   │   ├── front_desk/    # Check-in, Check-out, Walk-in
│   │   │   ├── admin/         # Hotel, Room, User management
│   │   │   ├── housekeeping/  # Room cleaning tasks
│   │   │   └── support_device_screen.dart # P2P card operations
│   │   └── utils/             # Helpers, logout logic
│   └── pubspec.yaml
│
├── luxe-guest-app/            # Flutter Guest Mobile App
│   ├── lib/
│   └── pubspec.yaml
│
├── luxe-guest-web/            # Next.js Web Application
│   ├── app/                   # Next.js 14 App Router
│   ├── components/            # React components
│   ├── lib/                   # API clients, utilities
│   └── package.json
│
└── bruno-api/                 # API Testing (Bruno)
    ├── Auth/
    ├── Booking/
    ├── Customer/
    ├── FrontDesk/
    └── Hotels/

```

## Các tài khoản truy cập vào hệ thống

### Demo Accounts

> ⚠️ **Security Note**: For production deployment, change all default passwords immediately.

- IT: `nguyenvanhau@it.luxe.vn` - `DemoPass2024!`
- Manager: `tranthichidao@manager.luxe.vn` - `DemoPass2024!`
- Frontdesk: `dvtrong@frontdesk.luxe.vn` - `DemoPass2024!`
- Servicedesk: `thanhthu@service-desk.luxe.vn` - `DemoPass2024!`
- Outlet: `thaivy@outlet-staff.luxe.vn` - `DemoPass2024!`
- Housekeeping: `tranlanhuong@housekeeping.luxe.vn` - `DemoPass2024!`
- OTA: `nchuminh@ota.luxe.vn` - `DemoPass2024!`