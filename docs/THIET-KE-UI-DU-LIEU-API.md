# Thiết kế màn hình, dữ liệu và API

Tài liệu phác thảo ứng dụng quản lý tài chính cá nhân kết hợp nhận diện hóa đơn. Nền tảng đăng nhập và CRUD giao dịch nhập tay đã có; ngân sách, báo cáo và tích hợp OCR thật vẫn đang được phát triển.

## 1. Điều hướng chính

```mermaid
flowchart LR
    Login[Đăng nhập] --> Overview[Tổng quan]
    Overview --> Add[Thêm giao dịch]
    Add -->|Nhập tay| History[Lịch sử]
    Add -->|Từ hóa đơn| Camera[Chụp hóa đơn]
    Camera --> OCR[Xác nhận OCR]
    OCR --> History
    Overview --> History
    Overview --> Reports[Báo cáo]
    History --> Add
```

Thanh điều hướng dưới cùng đề xuất: **Tổng quan · Lịch sử · Báo cáo · Tài khoản**. Nút thêm giao dịch nổi bật ở Tổng quan và Lịch sử.

## 2. Phác thảo màn hình

### 2.1 Đăng nhập

```text
┌────────────────────────────────┐
│       TÀI CHÍNH CÁ NHÂN        │
│       Quản lý chi tiêu dễ hơn  │
│                                │
│  Email                         │
│  [__________________________]  │
│  Mật khẩu                      │
│  [__________________________]  │
│  [ ] Ghi nhớ đăng nhập         │
│                                │
│  [          Đăng nhập        ] │
│  Chưa có tài khoản? Đăng ký    │
│  Quên mật khẩu?                │
└────────────────────────────────┘
```

- Kiểm tra email/mật khẩu và thông báo lỗi ngay dưới trường tương ứng.
- Không lưu mật khẩu dạng văn bản trên thiết bị hoặc máy chủ.
- Sau đăng nhập thành công, chuyển tới Tổng quan.

### 2.2 Tổng quan

```text
┌────────────────────────────────┐
│ Xin chào, Sang             [☺] │
│ Tháng 11, 2026             [‹ ›]│
│                                │
│ SỐ DƯ THU CHI                  │
│ 12.500.000 ₫                   │
│ Thu 18.000.000 ₫ | Chi 5.500.000│
│                                │
│ NGÂN SÁCH THÁNG                │
│ Đã dùng 5.500.000 / 8.000.000 ₫│
│ [█████████████░░░░░] 69%       │
│                                │
│ Chi tiêu gần đây       Xem tất cả│
│ • Cà phê       Ăn uống   45.000 ₫│
│ • Siêu thị     Mua sắm  320.000 ₫│
│                                │
│ [ + Thêm giao dịch ]           │
│ Tổng quan | Lịch sử | Báo cáo  │
└────────────────────────────────┘
```

- Bộ chọn tháng cập nhật số thu, chi và tiến độ ngân sách.
- Hiển thị 3–5 giao dịch gần nhất.
- Trạng thái chưa có dữ liệu có lời mời thêm giao dịch.

### 2.3 Thêm giao dịch

```text
┌────────────────────────────────┐
│ ‹  Thêm giao dịch              │
│ [ Chi tiêu ] [ Thu nhập ]      │
│                                │
│ Số tiền                        │
│ [                 0 ₫       ] │
│ Danh mục       [Chọn danh mục⌄]│
│ Ngày           [14/11/2026   ▦]│
│ Tên cửa hàng/nguồn thu         │
│ [__________________________]  │
│ Ghi chú                        │
│ [__________________________]  │
│                                │
│ [ Lưu giao dịch ]              │
│ [ Quét hóa đơn ]               │
└────────────────────────────────┘
```

- `Chi tiêu/Thu nhập` quyết định danh sách danh mục phù hợp.
- Số tiền phải lớn hơn 0; mặc định ngày hiện tại và đơn vị VND.
- `Quét hóa đơn` mở camera/chọn ảnh và chuyển sang quy trình OCR.

### 2.4 Chụp hóa đơn

```text
┌────────────────────────────────┐
│ ×  Quét hóa đơn                │
│                                │
│ ┌────────────────────────────┐ │
│ │                            │ │
│ │   Khung căn chỉnh hóa đơn  │ │
│ │   Giữ đủ sáng, tránh lóa   │ │
│ │                            │ │
│ └────────────────────────────┘ │
│                                │
│ [Thư viện]       [ ● Chụp ]    │
│ Mẹo: đặt hóa đơn trên nền phẳng│
└────────────────────────────────┘
```

- Tự phát hiện biên hóa đơn, cắt ảnh và cân chỉnh phối cảnh khi có thể.
- Cho phép chụp lại hoặc chọn ảnh khác.
- Hiển thị tiến trình khi gửi ảnh và xử lý OCR.
- Nếu chưa cấp quyền camera, giải thích mục đích và cung cấp đường chọn ảnh.

### 2.5 Xác nhận dữ liệu OCR

```text
┌────────────────────────────────┐
│ ‹  Kiểm tra hóa đơn             │
│ [Ảnh hóa đơn thu nhỏ] [Xem ảnh] │
│                                │
│ Cửa hàng   [Mini Mart_______]  │
│ Ngày       [14/11/2026______]  │
│ Tổng tiền  [325.000_________₫] │
│ Danh mục   [Mua sắm________⌄]  │
│ Độ tin cậy tổng tiền: 92%      │
│                                │
│ Các trường độ tin cậy thấp cần │
│ được đánh dấu để người dùng sửa.│
│ [Quét lại]   [Xác nhận & lưu]  │
└────────────────────────────────┘
```

- Đây là bước bắt buộc trước khi phát sinh giao dịch từ hóa đơn.
- Cho sửa cửa hàng, ngày, tổng tiền và danh mục.
- Không hiển thị điểm tin cậy như cam kết chính xác; dùng nó để hướng người dùng kiểm tra.
- OCR lỗi: giữ ảnh, hiển thị lý do phù hợp và cho thử lại/nhập thủ công.

### 2.6 Lịch sử giao dịch

```text
┌────────────────────────────────┐
│ Lịch sử                 [🔍]   │
│ [Tháng 11⌄] [Tất cả loại⌄]     │
│ [Danh mục⌄] [Bộ lọc ngày]      │
│                                │
│ Hôm nay                        │
│ • Cà phê       Ăn uống   -45.000│
│ • Lương        Thu nhập +18.000k│
│ Hôm qua                        │
│ • Siêu thị     Mua sắm  -320.000│
│                                │
│ [ + ]                          │
│ Tổng quan | Lịch sử | Báo cáo  │
└────────────────────────────────┘
```

- Lọc theo tháng/khoảng ngày, loại thu chi, danh mục; hỗ trợ tìm theo ghi chú/cửa hàng.
- Chạm giao dịch để xem chi tiết, sửa hoặc xóa có xác nhận trong giao diện.
- Tải theo trang để danh sách dài không ảnh hưởng hiệu năng.

### 2.7 Báo cáo

```text
┌────────────────────────────────┐
│ Báo cáo                        │
│ [Tháng 11, 2026             ⌄] │
│ Thu 18.000.000 ₫  Chi 5.500.000₫│
│                                │
│ CHI TIÊU THEO THỜI GIAN         │
│       [Biểu đồ cột theo tuần]   │
│                                │
│ THEO DANH MỤC                   │
│ Ăn uống        1.200.000 ₫  22%│
│ Mua sắm        2.500.000 ₫  45%│
│ Đi lại           800.000 ₫  15%│
│ Khác           1.000.000 ₫  18%│
│                                │
│ Ngân sách đã dùng 69%           │
└────────────────────────────────┘
```

- Tổng hợp thu/chi và biểu đồ theo tuần/tháng.
- So sánh chi theo danh mục và ngân sách.
- Bộ lọc kỳ báo cáo; trạng thái rỗng nếu chưa có giao dịch.

## 3. Mô hình dữ liệu

### 3.1 ERD

```mermaid
erDiagram
    USER ||--o{ CATEGORY : owns
    USER ||--o{ TRANSACTION : records
    USER ||--o{ BUDGET : sets
    USER ||--o{ RECEIPT : uploads
    CATEGORY ||--o{ TRANSACTION : classifies
    CATEGORY o|--o{ BUDGET : limits
    RECEIPT o|--o| TRANSACTION : creates

    USER {
      uuid id PK
      string email UK
      string password_hash
      string display_name
      datetime created_at
      datetime updated_at
    }
    CATEGORY {
      uuid id PK
      uuid user_id FK
      string name
      string type
      boolean is_default
      datetime created_at
    }
    TRANSACTION {
      uuid id PK
      uuid user_id FK
      uuid category_id FK
      uuid receipt_id FK
      string type
      decimal amount
      string currency
      date transaction_date
      string merchant
      string note
      datetime created_at
      datetime updated_at
    }
    BUDGET {
      uuid id PK
      uuid user_id FK
      uuid category_id FK
      decimal amount_limit
      string currency
      date period_start
      date period_end
      datetime created_at
    }
    RECEIPT {
      uuid id PK
      uuid user_id FK
      string image_key
      string status
      string merchant
      date receipt_date
      decimal total_amount
      string currency
      json ocr_fields
      text raw_ocr_text
      datetime created_at
      datetime confirmed_at
    }
```

### 3.2 Quy tắc dữ liệu

- Dùng UUID làm khóa chính; mọi truy vấn dữ liệu cá nhân phải giới hạn theo `user_id`.
- `amount` và `amount_limit` dùng kiểu số thập phân chính xác (`NUMERIC/DECIMAL`), không dùng số thực dấu phẩy động. Với VND, lưu số nguyên theo đơn vị đồng cũng là lựa chọn hợp lệ.
- `type` của giao dịch và danh mục là `income` hoặc `expense`; số tiền luôn dương, dấu thu/chi thể hiện bằng `type`.
- `receipt_id` trên giao dịch là tùy chọn và duy nhất: một hóa đơn được xác nhận tạo tối đa một giao dịch.
- Danh mục mặc định có `user_id = NULL` và `is_default = true`; danh mục cá nhân có `user_id` tương ứng. Không cho phép người dùng khác gán danh mục riêng.
- Ngân sách tổng có `category_id = NULL`; ngân sách theo danh mục có `category_id` cụ thể. Không cho phép các kỳ cùng người dùng, cùng danh mục bị chồng lấn ngoài chủ đích.
- Lưu ảnh bên ngoài cơ sở dữ liệu (object storage hoặc file store riêng), chỉ lưu `image_key`. URL tải ảnh nên được ký thời hạn ngắn.
- `ocr_fields` lưu các giá trị OCR chuẩn hóa và confidence theo trường. `raw_ocr_text` có thể chứa thông tin riêng tư; cần quyền truy cập hạn chế và chính sách xóa/retention.
- Nên tạo index cho `(user_id, transaction_date)`, `(user_id, category_id, transaction_date)`, `(user_id, period_start, period_end)` và `(user_id, status)` trên receipts.

### 3.3 Trạng thái Receipt

`uploaded → processing → review_required → confirmed`

Kết thúc thay thế: `failed` (có thể thử lại) hoặc `discarded`. `confirmed` chỉ khi người dùng xác nhận và giao dịch được tạo trong cùng transaction DB để tránh lệch dữ liệu.

## 4. API REST dự kiến

### Quy ước chung

- Base path: `/api/v1`; JSON UTF-8, ngày theo ISO-8601 (`YYYY-MM-DD`), thời gian UTC.
- Các endpoint riêng tư dùng `Authorization: Bearer <access_token>`.
- Phản hồi lỗi thống nhất: `{"error":{"code":"VALIDATION_ERROR","message":"...","details":{}}}`.
- Danh sách dùng `limit` và `cursor` (hoặc page/size nếu nhóm chọn phân trang offset); mặc định giới hạn nhỏ.
- Mỗi tài nguyên chỉ được đọc/sửa/xóa khi thuộc người dùng hiện tại.

### Xác thực

| Method | Endpoint | Mục đích |
|---|---|---|
| `POST` | `/auth/register` | Đề xuất, chưa triển khai |
| `POST` | `/auth/login` | Đăng nhập, trả access token (đã triển khai) |
| `POST` | `/auth/refresh` | Cấp access token mới nếu dùng refresh token |
| `POST` | `/auth/logout` | Thu hồi refresh token |
| `GET` | `/auth/me` | Xem hồ sơ hiện tại (đã triển khai) |

Ví dụ đăng nhập:

```json
{
  "email": "user@example.com",
  "password": "user-password"
}
```

```json
{
  "access_token": "<token>",
  "token_type": "bearer",
  "expires_in": 3600,
  "user": { "id": "uuid", "display_name": "Sang" }
}
```

### Giao dịch, danh mục và ngân sách

| Method | Endpoint | Mục đích |
|---|---|---|
| `GET` | `/transactions?from=&to=&type=&category_id=&limit=&cursor=` | Lịch sử/lọc giao dịch |
| `POST` | `/transactions` | Tạo giao dịch nhập tay |
| `GET` | `/transactions/{id}` | Chi tiết giao dịch |
| `PATCH` | `/transactions/{id}` | Sửa giao dịch |
| `DELETE` | `/transactions/{id}` | Xóa giao dịch |
| `GET` | `/categories?type=` | Lấy danh mục mặc định và cá nhân |
| `POST` | `/categories` | Tạo danh mục cá nhân |
| `PATCH` | `/categories/{id}` | Sửa danh mục |
| `DELETE` | `/categories/{id}` | Xóa danh mục nếu không còn tham chiếu hoặc yêu cầu thay thế |
| `GET` | `/budgets?month=YYYY-MM` | Lấy ngân sách kỳ |
| `POST` | `/budgets` | Tạo ngân sách |
| `PATCH` | `/budgets/{id}` | Sửa ngân sách |
| `DELETE` | `/budgets/{id}` | Xóa ngân sách |

Payload giao dịch:

```json
{
  "type": "expense",
  "amount": "325000",
  "currency": "VND",
  "category_id": "uuid",
  "transaction_date": "2026-11-14",
  "merchant": "Mini Mart",
  "note": "Đồ dùng gia đình"
}
```

### Hóa đơn và OCR

| Method | Endpoint | Mục đích |
|---|---|---|
| `POST` | `/receipts/scan` | (Bearer) Nhận ảnh multipart, chạy OCR và trả bản nháp |
| `GET` | `/receipts/{id}` | Lấy trạng thái/kết quả hóa đơn đã lưu |
| `POST` | `/receipts/{id}/confirm` | Xác nhận trường đã sửa và tạo giao dịch |
| `POST` | `/receipts/{id}/retry` | Chạy OCR lại khi thất bại |
| `DELETE` | `/receipts/{id}` | Xóa hóa đơn chưa dùng/đánh dấu discard |

Payload `confirm`:

```json
{
  "merchant": "Mini Mart",
  "receipt_date": "2026-11-14",
  "total_amount": "325000",
  "currency": "VND",
  "category_id": "uuid",
  "note": "Đồ dùng gia đình"
}
```

Phản hồi OCR dự kiến:

```json
{
  "receipt_id": "uuid",
  "status": "review_required",
  "fields": {
    "merchant": { "value": "Mini Mart", "confidence": 0.94 },
    "receipt_date": { "value": "2026-11-14", "confidence": 0.88 },
    "total_amount": { "value": "325000", "confidence": 0.92 },
    "currency": { "value": "VND", "confidence": 0.99 }
  },
  "image_url": "<short-lived-url>"
}
```

Hiện backend có `POST /api/v1/receipts/scan` yêu cầu Bearer token, nhận field multipart `image`, kiểm tra JPEG/PNG/WebP và giới hạn dung lượng, sau đó gọi adapter OCR. Tích hợp provider thật và lưu Receipt/Transaction vẫn chưa có; các endpoint còn lại ở trên là đề xuất.

### Tổng quan và báo cáo

| Method | Endpoint | Mục đích |
|---|---|---|
| `GET` | `/dashboard/summary?month=YYYY-MM` | Tổng thu, tổng chi, số dư kỳ, ngân sách và giao dịch gần đây |
| `GET` | `/reports/cashflow?from=&to=&group_by=day\|week\|month` | Chuỗi thu/chi theo thời gian |
| `GET` | `/reports/categories?from=&to=&type=expense` | Tổng hợp theo danh mục và tỷ lệ |
| `GET` | `/reports/budget-vs-actual?month=YYYY-MM` | Ngân sách và chi thực tế theo danh mục |

### Mã trạng thái và xử lý lỗi

- `400` dữ liệu không hợp lệ hoặc trạng thái không cho phép.
- `401` thiếu/sai/hết hạn token; `403` không có quyền trên tài nguyên.
- `404` tài nguyên không tồn tại hoặc không thuộc người dùng.
- `413` ảnh quá lớn; `415` định dạng ảnh không hỗ trợ.
- `422` lỗi validation; `429` giới hạn tần suất.
- `503` dịch vụ OCR chưa cấu hình hoặc tạm thời không khả dụng.

## 5. Trạng thái hiện tại và quy ước thiết kế

### 5.1 Đã có trong repository

- `POST /api/v1/auth/login` và `GET /api/v1/auth/me` đã triển khai. Tài khoản hiện được tạo qua CLI; API đăng ký và khôi phục mật khẩu chưa có.
- Mobile có luồng khôi phục phiên, màn hình đăng nhập, lưu access token bằng `flutter_secure_storage`, và trang Tổng quan khởi đầu. Giao dịch/chi tiêu trên trang hiện là placeholder.
- `POST /api/v1/receipts/scan` hiện yêu cầu Bearer token, nhận multipart field `image`, chỉ chấp nhận JPEG/PNG/WebP, giới hạn kích thước và gọi adapter OCR. Endpoint chưa lưu Receipt và provider OCR có thể trả lỗi 503 nếu chưa cấu hình.
- Các màn hình, bảng dữ liệu và API nghiệp vụ bên dưới là thiết kế đề xuất; không coi là đã hoạt động cho tới khi được triển khai.

### 5.2 Quy tắc chung

- UI dùng các trạng thái loading, nội dung, rỗng, lỗi có thể thử lại và lỗi validation. Không hiển thị số liệu ví dụ như dữ liệu thật; wireframe chỉ minh họa bố cục.
- API nghiệp vụ yêu cầu Bearer token. Mọi truy vấn và thao tác phải ràng buộc `user_id` từ token; tài nguyên của người khác nên trả 404 để không tiết lộ sự tồn tại.
- Ngày nghiệp vụ dùng `YYYY-MM-DD`, thời điểm hệ thống lưu UTC. Tiền VND dùng số nguyên đồng hoặc NUMERIC chính xác; JSON trả tiền dưới dạng chuỗi thập phân để tránh sai số ở client.
- `from` và `to` là hai đầu mút bao gồm; cần thống nhất múi giờ khi gom nhóm báo cáo. Giao dịch theo ngày địa phương của người dùng, mặc định `Asia/Ho_Chi_Minh`.
- Danh sách dùng `limit` và `cursor`; response có `items` và `next_cursor` (null khi hết). Giá trị `limit` mặc định 20, tối đa 100.
- Lỗi nghiệp vụ dùng cấu trúc `{"error":{"code":"...","message":"...","details":{}}}`. FastAPI hiện có thể trả lỗi validation theo định dạng mặc định; chuẩn hóa envelope là phần đề xuất.

## 6. Chi tiết hành vi màn hình và trạng thái

Các wireframe ở mục 2 là bố cục tham khảo. Hành vi cần thống nhất khi triển khai:

| Màn hình | Loading | Rỗng | Lỗi và hành động |
|---|---|---|---|
| Đăng nhập | Khóa nút gửi, hiện tiến trình | Không áp dụng | Báo lỗi định dạng tại trường; sai thông tin đăng nhập báo chung; lỗi mạng cho phép thử lại. Đăng ký/Quên mật khẩu chỉ hiển thị khi các luồng đó được triển khai. |
| Tổng quan | Skeleton cho thẻ tổng kết, ngân sách, giao dịch | Hiện lời mời tạo giao dịch đầu tiên và nút thêm | Có thể tải lại; lỗi một widget không làm mất toàn bộ trang. Chọn tháng cập nhật tất cả dữ liệu cùng kỳ. |
| Thêm giao dịch | Nạp danh mục; khóa nút lưu khi đang gửi | Nếu chưa có danh mục phù hợp, đề nghị tạo danh mục hoặc dùng danh mục mặc định | Giữ dữ liệu đã nhập khi lỗi mạng/validation; đánh dấu số tiền, loại, ngày và danh mục sai. Lưu thành công quay lại nơi gọi và làm mới dữ liệu. |
| Chụp/chọn hóa đơn | Hiện tiến trình tải ảnh và OCR, chống gửi lặp | Hướng dẫn chụp/chọn ảnh | Từ chối loại ảnh/kích thước không hợp lệ với hướng dẫn cụ thể; lỗi OCR giữ ảnh để thử lại hoặc nhập tay; quyền camera bị từ chối vẫn cho chọn thư viện. |
| Xác nhận OCR | Hiện trạng thái đang xử lý nếu API chưa trả kết quả cuối | Không áp dụng | Đánh dấu trường thiếu/độ tin cậy thấp để người dùng kiểm tra; giữ các chỉnh sửa khi retry hợp lý; chỉ cho xác nhận khi tổng tiền/ngày hợp lệ và yêu cầu API thành công. |
| Lịch sử | Skeleton theo nhóm ngày | Thông báo không có giao dịch phù hợp và nút xóa bộ lọc/thêm giao dịch | Giữ bộ lọc, cho tải lại; phân trang khi cuộn. Xóa cần xác nhận và cập nhật tổng số liệu sau khi thành công. |
| Báo cáo | Placeholder biểu đồ và tổng số | Không có giao dịch trong kỳ: giải thích và liên kết thêm giao dịch | Lỗi tải từng biểu đồ có thể thử lại riêng; đổi kỳ tải lại toàn bộ thống kê liên quan. |

Điều hướng: đăng nhập thành công tới Tổng quan; tab chính gồm Tổng quan, Lịch sử, Báo cáo và Tài khoản. Thêm giao dịch là hành động nổi bật. Luồng hóa đơn là Chụp/chọn → OCR → Xác nhận → chi tiết giao dịch/Lịch sử. Nút quay lại từ OCR không được âm thầm xóa ảnh hoặc bản nháp; cần lựa chọn giữ lại hoặc hủy.

## 7. Chi tiết mô hình dữ liệu và ràng buộc

ERD ở mục 3.1 là mô hình logic. Để hỗ trợ SQLite lẫn PostgreSQL, có thể biểu diễn UUID dạng TEXT trong SQLite và UUID native trong PostgreSQL; thời điểm ISO-8601 UTC dạng TEXT trong SQLite và TIMESTAMPTZ trong PostgreSQL; JSON OCR dạng TEXT có validation ở ứng dụng hoặc JSONB ở PostgreSQL.

Ràng buộc đề xuất bổ sung:

- `users.email` unique sau khi trim và lowercase; `password_hash` không bao giờ trả qua API. `updated_at` có thể cập nhật ở tầng ứng dụng.
- `categories.type` chỉ nhận `income`/`expense`; tên không rỗng. Nên unique theo người sở hữu, loại và tên chuẩn hóa. Danh mục mặc định có thể dùng owner null; cần quy tắc unique tương thích SQLite/PostgreSQL hoặc quản lý ở tầng ứng dụng.
- `transactions.amount > 0`, `type` thuộc tập cho phép, `currency` là mã ISO 4217 (phiên bản đầu chỉ dùng VND). Category phải có cùng loại và là danh mục mặc định hoặc thuộc cùng user. Dùng `ON DELETE RESTRICT` hoặc quy trình thay danh mục trước khi xóa danh mục đang được dùng.
- `transactions.receipt_id` nullable và unique. Đồng thời dùng unique `(user_id, id)`/ràng buộc tương ứng để bảo đảm receipt và transaction cùng chủ sở hữu; kiểm tra này phải thực hiện trong transaction DB.
- `budgets.amount_limit > 0`, `period_start <= period_end`; category nếu có phải là expense và thuộc user hoặc là danh mục mặc định. Mô hình kỳ tháng nên chuẩn hóa `period_start` là ngày đầu tháng, `period_end` là ngày cuối tháng; unique theo `(user_id, category_id, period_start, period_end)` để không tạo hai ngân sách trùng kỳ. Nếu hỗ trợ khoảng tùy chỉnh, kiểm tra chồng lấn ở service/transaction vì CHECK đơn giản không bảo đảm được.
- `receipts.status` chỉ thuộc enum trạng thái đã định; tổng tiền OCR có thể null trước khi nhận diện hoặc khi thất bại, nếu có thì không âm. Lưu `confirmed_by_user_id` không cần thiết nếu chỉ chủ sở hữu được xác nhận; `confirmed_at` và `transaction_id`/liên kết unique giúp đối soát.
- Bật foreign key enforcement trong SQLite. Tạo migrations có phiên bản trước khi thêm nhiều bảng hoặc chuyển PostgreSQL; không dựa lâu dài vào `CREATE TABLE IF NOT EXISTS` để tiến hóa schema.

Index đề xuất cụ thể:

- `users(email)` unique.
- `transactions(user_id, transaction_date DESC, id)` cho lịch sử; `(user_id, category_id, transaction_date)` cho báo cáo; unique `receipt_id` khi khác null (hỗ trợ bằng unique index).
- `categories(user_id, type, name)` và index loại danh mục mặc định phù hợp với cách truy vấn.
- `budgets(user_id, period_start, period_end)` và `(user_id, category_id, period_start)`.
- `receipts(user_id, status, created_at DESC)` và unique `transaction_id` hoặc `receipts.id` liên kết từ Transaction.

### Lưu trữ và vòng đời dữ liệu riêng tư

Ảnh hóa đơn nên lưu trong file/object storage riêng, mã hóa khi lưu và truyền; database chỉ giữ storage key cùng metadata. Không tạo URL công khai; cấp URL ký thời hạn ngắn sau khi xác thực chủ sở hữu. Local development có thể dùng thư mục riêng không được phục vụ tĩnh công khai, đặt ngoài source control. Giới hạn MIME bằng kiểm tra nội dung tệp, kích thước, số pixel và thời gian xử lý; không tin phần mở rộng do client cung cấp.

OCR text/fields có thể chứa thông tin nhạy cảm. Chỉ lưu những trường cần cho sửa/xác nhận; nếu giữ raw OCR phục vụ nghiên cứu, cần tách quyền truy cập, ẩn danh hóa tập dữ liệu, xin phép phù hợp và đặt thời hạn xóa. Đề xuất mặc định xóa raw text sau 30 ngày kể từ khi xác nhận hoặc thất bại; giữ ảnh đã xác nhận tới khi người dùng xóa hóa đơn hoặc giao dịch liên quan, và cung cấp thao tác xóa rõ ràng. Đây là chính sách sản phẩm cần nhóm xác nhận trước triển khai.

## 8. Hợp đồng API chi tiết

Tất cả endpoint dưới đây dùng prefix `/api/v1`. Endpoint hiện có được đánh dấu **Đã có**; phần còn lại **Đề xuất**. Payload JSON minh họa rút gọn.

### 8.1 Xác thực

| Method | Đường dẫn | Trạng thái | Auth | Query/body và mục đích |
|---|---|---|---|---|
| POST | `/auth/login` | Đã có | Không | Body `{email,password}`; trả access token và user. |
| GET | `/auth/me` | Đã có | Bearer | Trả hồ sơ tài khoản hiện tại. |
| POST | `/auth/register` | Đề xuất | Không | Chỉ thêm nếu sản phẩm cho phép tự đăng ký; hiện tài khoản tạo qua CLI. |
| POST | `/auth/refresh`, `/auth/logout` | Chưa có/tuỳ chọn | Bearer hoặc refresh token | Chỉ cần khi thiết kế refresh token và cơ chế thu hồi phía máy chủ. |

Đăng nhập thất bại trả 401. Endpoint login hiện tại đã kiểm tra email và mật khẩu, trả token HS256; không trả hash mật khẩu.

### 8.2 Giao dịch

| Method | Đường dẫn | Auth | Tham số / mục đích |
|---|---|---|---|
| GET | `/transactions` | Bearer | `from`, `to`, `type`, `category_id`, `q`, `limit`, `cursor`; danh sách lọc theo user. |
| POST | `/transactions` | Bearer | Tạo giao dịch nhập tay. |
| GET | `/transactions/{transaction_id}` | Bearer | Chi tiết thuộc user hiện tại. |
| PATCH | `/transactions/{transaction_id}` | Bearer | Sửa các trường cho phép. |
| DELETE | `/transactions/{transaction_id}` | Bearer | Xóa giao dịch; phản hồi 204. |

Ví dụ POST/PATCH:

```json
{
  "type": "expense",
  "amount": "325000",
  "currency": "VND",
  "category_id": "<uuid>",
  "transaction_date": "2026-11-14",
  "merchant": "Mini Mart",
  "note": "Đồ dùng gia đình"
}
```

POST trả 201 cùng object giao dịch (`id`, các trường đã lưu, `created_at`, `updated_at`). GET list trả `{"items":[...],"next_cursor":null}`. Validate amount dương, category đúng loại/chủ sở hữu, ngày hợp lệ; idempotency key cho thao tác tạo có thể hỗ trợ khi mobile retry sau timeout.

### 8.3 Danh mục và ngân sách

| Method | Đường dẫn | Auth | Tham số / mục đích |
|---|---|---|---|
| GET | `/categories` | Bearer | `type`; trả danh mục mặc định phù hợp và danh mục của user. |
| POST | `/categories` | Bearer | Tạo danh mục cá nhân: `{name,type}`; trả 201. |
| PATCH | `/categories/{category_id}` | Bearer | Sửa tên danh mục thuộc user. |
| DELETE | `/categories/{category_id}` | Bearer | Xóa nếu không được tham chiếu hoặc có quy trình thay thế. |
| GET | `/budgets` | Bearer | `month=YYYY-MM`; trả ngân sách tổng và theo danh mục kèm chi thực tế. |
| POST | `/budgets` | Bearer | Tạo ngân sách. |
| PATCH | `/budgets/{budget_id}` | Bearer | Sửa hạn mức/kỳ. |
| DELETE | `/budgets/{budget_id}` | Bearer | Xóa ngân sách; phản hồi 204. |

Ví dụ tạo ngân sách theo tháng:

```json
{
  "category_id": "<uuid-hoac-null-cho-ngan-sach-tong>",
  "amount_limit": "8000000",
  "currency": "VND",
  "period_start": "2026-11-01",
  "period_end": "2026-11-30"
}
```

Response ngân sách nên gồm `amount_limit`, `spent_amount`, `remaining_amount`, `usage_ratio`; `usage_ratio` có thể lớn hơn 1 khi vượt hạn mức. Không suy ra rằng tạo ngân sách đã tự động ngăn người dùng ghi giao dịch vượt ngân sách.

### 8.4 Hóa đơn và OCR

| Method | Đường dẫn | Auth | Tham số / mục đích |
|---|---|---|---|
| POST | `/receipts/scan` | Đã có, Bearer | Multipart `image`; kiểm tra MIME khai báo và dung lượng, gọi adapter OCR. Đề xuất mở rộng để tạo Receipt và trả `receipt_id`. |
| GET | `/receipts/{receipt_id}` | Bearer | Lấy trạng thái/kết quả của receipt thuộc user. |
| POST | `/receipts/{receipt_id}/confirm` | Bearer | Gửi các giá trị người dùng xác nhận, tạo đúng một Transaction. |
| POST | `/receipts/{receipt_id}/retry` | Bearer | Chạy lại OCR khi trạng thái cho phép. |
| DELETE | `/receipts/{receipt_id}` | Bearer | Hủy/xóa receipt chưa xác nhận hoặc xóa theo chính sách retention. |

Request confirm:

```json
{
  "merchant": "Mini Mart",
  "receipt_date": "2026-11-14",
  "total_amount": "325000",
  "currency": "VND",
  "category_id": "<uuid>",
  "note": "Đồ dùng gia đình"
}
```

Response scan/review đề xuất:

```json
{
  "receipt_id": "<uuid>",
  "status": "review_required",
  "fields": {
    "merchant": {"value": "Mini Mart", "confidence": 0.94},
    "receipt_date": {"value": "2026-11-14", "confidence": 0.88},
    "total_amount": {"value": "325000", "confidence": 0.92},
    "currency": {"value": "VND", "confidence": 0.99}
  },
  "image_url": "<signed-short-lived-url>"
}
```

Xác nhận phải là thao tác nguyên tử: kiểm tra receipt thuộc user và đang ở `review_required`, kiểm tra idempotency/unique receipt association, tạo Transaction, cập nhật Receipt thành `confirmed` và gắn ID giao dịch trong cùng DB transaction. Gọi confirm lại sau thành công nên trả cùng transaction hiện có (200) hoặc lỗi xung đột rõ ràng (409), tuyệt đối không tạo giao dịch thứ hai.

Vòng đời đề xuất: `uploaded → processing → review_required → confirmed`; nhánh kết thúc/thử lại: `processing → failed → processing`, hoặc người dùng `discarded`. Retry có thể tạo attempt mới nhưng giữ receipt ID và lịch sử trạng thái cần thiết. Endpoint scan hiện tại chưa trả receipt ID ổn định nếu provider chỉ trả kết quả OCR; cần thay đổi khi bắt đầu lưu bản nháp.

### 8.5 Tổng quan và báo cáo

| Method | Đường dẫn | Auth | Query / response |
|---|---|---|---|
| GET | `/dashboard/summary` | Bearer | `month=YYYY-MM`; tổng thu, tổng chi, chênh lệch kỳ, ngân sách và giao dịch gần đây. |
| GET | `/reports/cashflow` | Bearer | `from`, `to`, `group_by=day\|week\|month`; chuỗi tổng thu/chi theo kỳ. |
| GET | `/reports/categories` | Bearer | `from`, `to`, `type=expense\|income`; tổng tiền, tỷ lệ và danh mục. |
| GET | `/reports/budget-vs-actual` | Bearer | `month=YYYY-MM`; hạn mức, thực chi, còn lại và tỷ lệ cho từng ngân sách. |

Ví dụ summary:

```json
{
  "month": "2026-11",
  "currency": "VND",
  "income_total": "18000000",
  "expense_total": "5500000",
  "net_total": "12500000",
  "budget": {"limit": "8000000", "spent": "5500000", "usage_ratio": 0.6875},
  "recent_transactions": []
}
```

### 8.6 Mã lỗi

- `400` trạng thái nghiệp vụ không cho phép hoặc tham số không hợp lệ; `401` thiếu/sai/hết hạn token.
- `404` tài nguyên không tồn tại hoặc không thuộc user; `409` trùng idempotency, receipt đã xác nhận, hoặc xung đột kỳ ngân sách.
- `413` ảnh quá lớn; `415` định dạng ảnh không hỗ trợ; `422` lỗi schema/validation; `429` giới hạn tần suất.
- `503` OCR provider chưa cấu hình hoặc tạm thời không sẵn sàng. Endpoint scan hiện đã dùng 400/413/415/503 cho các trường hợp tương ứng.

## 9. Thứ tự triển khai đề xuất

1. Nền tảng tài khoản hiện dùng SQLite local; trước khi triển khai nhiều người dùng cần chuyển PostgreSQL và thêm migrations phiên bản hóa.
2. Mở rộng xác thực (refresh/revoke token nếu cần) và phân quyền theo `user_id` cho tài nguyên nghiệp vụ.
3. CRUD giao dịch, danh mục và ngân sách.
4. Lưu Receipt và ảnh an toàn; hoàn thiện OCR scan, review, confirm.
5. Dashboard và báo cáo tổng hợp từ dữ liệu đã lưu.
6. Hoàn thiện UI theo các phác thảo, trạng thái rỗng/lỗi/loading và kiểm thử nghiệp vụ.
