# Quản lý tài chính cá nhân kết hợp nhận diện hóa đơn bằng AI

Ứng dụng di động giúp người dùng ghi chép và theo dõi chi tiêu. Người dùng có thể chụp ảnh hoặc tải ảnh hóa đơn; backend sẽ xử lý ảnh, nhận diện ký tự (OCR), trích xuất thông tin quan trọng và trả bản nháp giao dịch để người dùng kiểm tra trước khi lưu.

> **Đồ án tốt nghiệp** — nghiên cứu OCR và trích xuất thông tin Key–Value từ hóa đơn, kết hợp quản lý ngân sách và phân tích xu hướng tài chính cá nhân.

## Công nghệ

- **Mobile:** Flutter / Dart.
- **Backend API:** FastAPI / Python.
- **OCR dự kiến:** Google Vision hoặc AWS Textract, được gọi qua adapter để có thể thay đổi nhà cung cấp.
- **Database nền tảng local:** SQLite; có thể chuyển sang PostgreSQL khi triển khai nhiều người dùng.

## Chức năng dự kiến

- Tài khoản cá nhân và quản lý hồ sơ.
- Chụp ảnh hóa đơn hoặc chọn ảnh từ thư viện.
- Tự động cắt vùng hóa đơn, cân chỉnh góc và cải thiện chất lượng ảnh.
- OCR và trích xuất tên cửa hàng, ngày giao dịch, tổng tiền; có thể mở rộng sang chi tiết mặt hàng.
- Cho phép người dùng kiểm tra/chỉnh sửa kết quả trước khi tạo giao dịch.
- Quản lý giao dịch thu chi nhập tay: thêm, sửa, xóa, xem lịch sử và lọc theo ngày/danh mục.
- Danh mục thu chi mặc định; ngân sách và báo cáo sẽ được bổ sung sau.
- Báo cáo chi tiêu theo thời gian và danh mục.
- Nhập thủ công khi OCR không xử lý được.

## Luồng nhận diện hóa đơn

```mermaid
flowchart TD
    A[Chụp ảnh hoặc chọn ảnh] --> B[Tiền xử lý ảnh]
    B --> C[FastAPI nhận và kiểm tra ảnh]
    C --> D[Adapter Google Vision hoặc AWS Textract]
    D --> E[Trích xuất trường hóa đơn]
    E --> F[Người dùng kiểm tra và chỉnh sửa]
    F -->|Xác nhận| G[Tạo giao dịch]
    G --> H[Cập nhật ngân sách và báo cáo]
```

## Mục tiêu chất lượng và bảo mật

- Tỷ lệ nhận diện đúng **tổng số tiền tối thiểu 85%** trên tập hóa đơn phổ thông đã được gán nhãn (ví dụ siêu thị, quán cà phê).
- Luôn yêu cầu người dùng xác nhận kết quả OCR trước khi lưu thành giao dịch.
- Mã hóa dữ liệu tài chính nhạy cảm khi lưu trữ và bảo vệ dữ liệu trên đường truyền.
- Không lưu credentials cloud trong Git; dùng biến môi trường hoặc secret manager.

## Bắt đầu

### Backend

Cần Python 3.10 trở lên. Xem hướng dẫn chi tiết tại [backend/README.md](backend/README.md).

```bash
cd backend
python -m venv .venv
# Windows PowerShell:
.venv\Scripts\Activate.ps1
pip install -e .
Copy-Item .env.example .env
# Tạo secret: python -c "import secrets; print(secrets.token_hex(32))"
# Thay AUTH_SECRET_KEY trong backend/.env bằng giá trị vừa tạo
python -m app.create_user --email user@example.com --name "Nguyen Van A"
uvicorn app.main:app --reload
```

Chạy các lệnh backend từ thư mục `backend/`. CLI hỏi mật khẩu hai lần, không ghi mật khẩu ra màn hình; tài khoản được tạo trước khi đăng nhập. SQLite tự tạo tại `backend/data/spending_wallet.db`, dùng `PRAGMA user_version` để theo dõi schema. Mở `http://127.0.0.1:8000/docs` sau khi khởi chạy API. Endpoint OCR hiện là khung tích hợp; cần hoàn thành adapter và cấu hình cloud trước khi dùng OCR thật.

Kiểm thử backend (dùng `unittest` có sẵn trong Python): `python -m unittest discover -s tests` từ thư mục `backend/`.

### Mobile

Cần Flutter SDK. Xem [mobile/README.md](mobile/README.md). Android platform đã được sinh; iOS platform chưa được sinh trong repo.

## Cấu trúc repository

```text
mobile/                         Ứng dụng Flutter
  lib/core/                      Theme và thành phần dùng chung
  lib/features/home/             Màn hình tổng quan khởi đầu
backend/                         FastAPI backend
  app/api/routes/                Health check và API hóa đơn
  app/services/ocr/              Giao diện adapter OCR
  pyproject.toml                 Khai báo backend dependencies

docs/ARCHITECTURE.md             Kiến trúc và các phần còn thiếu
```

## Trạng thái hiện tại

Đã có khung Flutter, API health check, endpoint nhận ảnh và adapter OCR. Nền tảng xác thực email/mật khẩu, access token, endpoint hồ sơ, SQLite và quản lý giao dịch nhập tay đã được thêm. Tích hợp Google Vision/AWS Textract, ngân sách và báo cáo vẫn cần triển khai.

Tạo tài khoản qua CLI thay vì endpoint đăng ký để bản nền tảng không mở đăng ký công khai. `AUTH_SECRET_KEY` được xác thực khi backend khởi động; không dùng giá trị ví dụ ở `.env.example` để chạy thật. Mobile giữ phiên khi mạng tạm thời gián đoạn và cho phép thử kết nối lại hoặc đăng xuất.

## Thiết kế hệ thống

Xem [phác thảo màn hình, mô hình dữ liệu và API dự kiến](docs/THIET-KE-UI-DU-LIEU-API.md).

