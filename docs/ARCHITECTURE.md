# Kiến trúc khởi đầu

Repository dùng cấu trúc monorepo để app Flutter và API FastAPI cùng phiên bản hóa.

```text
mobile/                         Flutter app
  lib/app.dart                  Điều hướng phiên đăng nhập
  lib/core/                     Cấu hình API và thành phần dùng chung
  lib/features/auth/            Đăng nhập, API client và phiên
  lib/features/home/            Tổng quan
backend/                        FastAPI service
  app/api/routes/               Health, xác thực, hóa đơn, danh mục, giao dịch
  app/core/                     Cấu hình môi trường
  app/services/                 Xác thực và adapter OCR
  app/db.py                     Kết nối/khởi tạo SQLite
```

## Nền tảng tài khoản local

SQLite được chọn cho môi trường phát triển local vì không cần dịch vụ ngoài; file mặc định `backend/data/spending_wallet.db` bị loại khỏi Git. Bảng người dùng được khởi tạo từ schema version 1 khi backend khởi động. Tài liệu thiết kế vẫn khuyến nghị PostgreSQL khi triển khai nhiều người dùng; khi đó cần chuyển đổi database và bổ sung quy trình migration phù hợp.

Backend tạo access token HS256 có thời hạn bằng secret `AUTH_SECRET_KEY`; secret và TTL được xác thực khi khởi động. Mật khẩu được băm bằng scrypt. Tạo tài khoản qua lệnh CLI tương tác, không mở API đăng ký và không có mật khẩu seed. Mobile lưu token bằng secure storage và xác minh qua `GET /api/v1/auth/me` khi mở ứng dụng. Lỗi mạng tạm thời giữ token và hiển thị tùy chọn thử lại; phản hồi 401 xóa token bị từ chối.

SQLite schema được đánh phiên bản bằng `PRAGMA user_version` và khởi tạo lặp an toàn; phiên bản hiện tại là 1. Khi thay đổi schema cần thêm bước migration tăng phiên bản, không sửa dữ liệu người dùng bằng cách xóa database. `.env` là cấu hình local bị Git ignore; `.env.example` chỉ chứa giá trị minh họa.

Endpoints hiện có: `POST /api/v1/auth/login`, `GET /api/v1/auth/me`, `GET /health`, `POST /api/v1/receipts/scan`, `GET /api/v1/categories`, và CRUD `/api/v1/transactions` (các endpoint cá nhân yêu cầu Bearer token).

Schema SQLite version 2 thêm danh mục mặc định thu/chi và bảng giao dịch. Danh mục mặc định được seed idempotent. API giao dịch lưu tiền dưới dạng chuỗi Decimal chính xác; mọi truy vấn dùng `user_id` từ token. Mobile nhập tay, lọc danh sách theo khoảng ngày/danh mục, sửa và xóa giao dịch độc lập với OCR.

## Luồng OCR dự kiến

1. Mobile gửi ảnh multipart cùng Bearer token đến `POST /api/v1/receipts/scan`.
2. API kiểm tra loại tệp và kích thước ảnh.
3. Factory chọn adapter theo `OCR_PROVIDER`.
4. Adapter gọi Google Vision hoặc AWS Textract, rồi ánh xạ phản hồi về định dạng chung.
5. API trả thông tin hóa đơn cùng độ tin cậy để ứng dụng hiển thị cho người dùng xác nhận.
6. Chỉ sau xác nhận mới lưu giao dịch (chưa triển khai).

## Chưa bao gồm

Refresh token/thu hồi token phía máy chủ, đăng ký/khôi phục mật khẩu, PostgreSQL, OCR cloud thật, lưu ảnh an toàn, danh mục tùy chỉnh, ngân sách và báo cáo. Schema SQLite hiện version 2; thay đổi sau này cần migration bằng `PRAGMA user_version`. Chưa có kiểm thử tích hợp chạy ứng dụng Flutter trên thiết bị với backend thật.
