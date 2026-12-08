# Flutter mobile app

## Yêu cầu và chạy

Cần Flutter SDK với Dart SDK đi kèm và Android Studio/Xcode tùy nền tảng.

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

Kiểm tra và tạo gói Android debug:

```bash
flutter analyze
flutter test
flutter build apk --debug
```

APK được tạo tại `build/app/outputs/flutter-apk/app-debug.apk`. Build web release bằng `flutter build web --release` nếu cần xem giao diện trên trình duyệt.

## Kết nối backend và đăng nhập

Sau khi đăng nhập, chọn **Quản lý giao dịch** để nhập khoản thu/chi, xem lịch sử, lọc theo ngày hoặc danh mục, sửa và xóa giao dịch. Danh sách yêu cầu backend đang chạy và đồng bộ với SQLite; nhập tay hoạt động độc lập với OCR.

Tài khoản được tạo từ backend bằng `python -m app.create_user`; không có tài khoản/mật khẩu mẫu. Ứng dụng dùng `flutter_secure_storage` lưu access token an toàn, gọi `/api/v1/auth/me` để kiểm tra phiên khi khởi động. Token hết hạn/bị từ chối sẽ bị xóa và quay về màn hình đăng nhập; nút đăng xuất xóa token cục bộ.

Đặt URL bằng `--dart-define=API_BASE_URL=...`:

- Android Emulator: `http://10.0.2.2:8000` (mặc định).
- iOS Simulator: `http://127.0.0.1:8000`.
- Điện thoại thật: `http://<IPv4-máy-chạy-backend>:8000`; cùng mạng và firewall cho phép cổng 8000. Chạy backend với `uvicorn app.main:app --host 0.0.0.0 --port 8000`.

HTTP chỉ dùng khi phát triển local; Android cho phép cleartext trong build debug để gọi backend local. Bản release cần HTTPS. Thư mục platform Android đã được khởi tạo trong repo; iOS chưa được sinh.

Để xác nhận kết nối, chạy backend, tạo tài khoản bằng `python -m app.create_user --email ... --name ...` (từ thư mục `backend/`), sau đó đăng nhập trên mobile. Màn hình tổng quan hiển thị tên tài khoản lấy từ `GET /api/v1/auth/me`. Nếu khởi động app lúc backend tạm ngắt, ứng dụng giữ token và cho thử lại; phản hồi 401 sẽ xóa token hết hạn/không hợp lệ. Nút đăng xuất xóa token cục bộ.
