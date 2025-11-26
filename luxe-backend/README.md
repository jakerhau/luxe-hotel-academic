# Backend Project

## Hướng dẫn cho dev
- Clone project về từ Github
- Lên Huly nhóm, Documents > Tài liệu công việc > Env.
- Sao chép nội dung vào các file môi trường tương ứng.

## Quan trọng secret, bắt buộc phải thực hiện
Thử chỉnh sửa nội dung 2 file env là compose.yaml và application.properties, nếu thấy file bị git track thay đổi, thì hãy chạy các câu lệnh sau để untrack.

- Đối với file compose.yaml.
```cmd
git update-index --assume-unchanged compose.yaml
```

- Đối với file application.properties
```cmd
git update-index --assume-unchanged src/main/resources/application.properties
```

## Lệnh chạy backend thông qua Docker
- Không cần cấu hình môi trường Java.
- Cần mở sẵn Docker Desktop.
```cmd
docker compose up --build
```