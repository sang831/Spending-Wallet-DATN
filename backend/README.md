# FastAPI backend

## Cài đặt và chạy

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -e .
Copy-Item .env.example .env
python -c "import secrets; print(secrets.token_hex(32))"
# Dán secret vừa sinh vào AUTH_SECRET_KEY trong .env
python -m app.create_user --email user@example.com --name "Nguyen Van A"
uvicorn app.main:app --reload
```

Chạy toàn bộ lệnh từ thư mục `backend/`. Không commit `.env`; tệp này đã bị Git ignore. `AUTH_SECRET_KEY` cần ít nhất 32 ký tự và được kiểm tra lúc khởi động. `ACCESS_TOKEN_TTL_SECONDS` mặc định 3600, giá trị cấu hình phải từ 60 giây trở lên.

SQLite là database local mặc định, không cần cài dịch vụ riêng. Schema `users`, `categories`, `transactions` được migration an toàn đến version 2 (`PRAGMA user_version`); khởi động lại không xóa tài khoản/giao dịch. File mặc định `data/spending_wallet.db` bị loại khỏi Git. Đổi vị trí bằng `DATABASE_PATH`.

Lệnh tạo user hỏi mật khẩu qua prompt ẩn, yêu cầu tối thiểu 12 ký tự và không có tài khoản mặc định. Mật khẩu được băm bằng scrypt. Endpoint đăng nhập trả access token HS256; cấu hình `AUTH_SECRET_KEY` bằng chuỗi ngẫu nhiên ít nhất 32 ký tự và `ACCESS_TOKEN_TTL_SECONDS` (mặc định 3600 giây).

API đăng ký chưa mở; để cấp tài khoản local/dev, dùng lệnh CLI trên. Endpoint hồ sơ yêu cầu Bearer token; không có endpoint logout phía server vì access token hiện là stateless và thời hạn ngắn. Logout trên mobile xóa token lưu trên thiết bị.

- Health check: `GET /health`
- Đăng nhập: `POST /api/v1/auth/login` với `{"email":"user@example.com","password":"..."}`
- Hồ sơ hiện tại: `GET /api/v1/auth/me` với `Authorization: Bearer <access_token>`
- Nhận ảnh hóa đơn: `POST /api/v1/receipts/scan` (multipart field `image`)
- Danh mục: `GET /api/v1/categories?type=income|expense`
- Giao dịch: `GET/POST /api/v1/transactions`, `GET/PATCH/DELETE /api/v1/transactions/{id}`. Danh sách nhận bộ lọc `from`, `to`, `type`, `category_id`; các endpoint yêu cầu Bearer token.
- Tài liệu API: `/docs`

Chạy backend tests (không cần cài pytest) bằng `python -m unittest discover -s tests`.

`CORS_ORIGINS` nhận danh sách origin tin cậy phân tách bằng dấu phẩy; để trống cho ứng dụng native. OCR hiện là adapter khung, chưa gọi Google Vision hoặc AWS Textract; không commit credentials vào repository.
