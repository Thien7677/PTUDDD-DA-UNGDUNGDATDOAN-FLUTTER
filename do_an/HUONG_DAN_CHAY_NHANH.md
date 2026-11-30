# Hướng dẫn chạy nhanh No Nê (nhánh `feature/danh-gia-nhan-xet`)

Tài liệu ngắn gọn để thành viên nhóm lấy mã về, chạy ứng dụng và thử ngay chức năng **đặt món + đánh giá sao & nhận xét** trên Firebase dùng chung **`no-ne-food`**.

> **Lưu ý:** `firestore.rules` (bao gồm phần quyền cho `danhgia`) đã được Publish lên dự án `no-ne-food`, nên bạn **không cần thao tác lại trên Firebase Console**.

---

## 1. Lấy mã và chạy ứng dụng (Web)

### Trường hợp đã clone repo trước đó
Mở Terminal tại thư mục gốc repository (`PTUDDD-DA-UNGDUNGDATDOAN-FLUTTER`):

```powershell
git fetch origin
git switch --track origin/feature/danh-gia-nhan-xet
cd do_an
Copy-Item cauhinh_firebase.nhom.json cauhinh_firebase.json
flutter pub get
flutter run -d chrome --dart-define-from-file=cauhinh_firebase.json
```

*(Nếu máy đã từng chuyển sang nhánh `feature/danh-gia-nhan-xet` trước đó, chỉ cần chạy `git switch feature/danh-gia-nhan-xet` rồi `git pull --ff-only`.)*

### Trường hợp clone mới hoàn toàn
```powershell
git clone --branch feature/danh-gia-nhan-xet https://github.com/Thien7677/PTUDDD-DA-UNGDUNGDATDOAN-FLUTTER.git
cd PTUDDD-DA-UNGDUNGDATDOAN-FLUTTER\do_an
Copy-Item cauhinh_firebase.nhom.json cauhinh_firebase.json
flutter pub get
flutter run -d chrome --dart-define-from-file=cauhinh_firebase.json
```

### Lưu ý khi chạy trên máy
- Nếu máy dùng **Microsoft Edge** (không có Chrome), đổi `-d chrome` thành `-d edge`.
- Nếu chạy bằng **VS Code (F5)**: mở đúng thư mục `do_an/` (nơi có `pubspec.yaml`), chọn cấu hình **No Nê · Firebase Web** hoặc **No Nê · Firebase của nhóm**.
- Nếu chạy trong **Android Studio**: vào `Run -> Edit Configurations...` của `main.dart`, thêm `--dart-define-from-file=cauhinh_firebase.json` vào ô **Additional run args** và chọn thiết bị **Chrome / Edge (web)**.
- Không chạy `flutter run` thiếu `--dart-define-from-file=cauhinh_firebase.json` và không chạy bản Windows/Android (bản hiện tại mới cấu hình key Web trong `cauhinh_firebase.nhom.json`).

---

## 2. Tài khoản đăng nhập demo

Đăng nhập bằng **Email** và **Mật khẩu** (phân biệt chữ hoa/thường, xem thêm trong [TAI_KHOAN_DEMO.md](TAI_KHOAN_DEMO.md)):

| Vai trò | Email | Mật khẩu |
|---|---|---|
| Khách đặt món | `khach@example.com` | `Demo1234` |
| Chủ quán Phở Hà Nội | `pho@example.com` | `Demo1234` |
| Chủ quán Pizza Nhà Mình | `pizza@example.com` | `Demo1234` |
| Admin ứng dụng | `admin@example.com` | `Demo1234` |

*(Muốn thử nhiều vai trò cùng lúc, hãy mở bằng cửa sổ Ẩn danh hoặc trình duyệt khác để tránh đè phiên đăng nhập.)*

---

## 3. Thử nhanh luồng Đánh giá & Nhận xét

1. Đăng nhập tài khoản **Khách** (`khach@example.com`), đặt món hoặc mở đơn ở trạng thái **Đang giao** / **Đã giao**.
2. Khi khách bấm **"Tôi đã nhận được hàng"** (chuyển đơn sang **Đã giao**), hộp thoại đánh giá tự động bật lên; nếu đơn đã giao mà chưa đánh giá, vào chi tiết đơn bấm nút **"Đánh giá đơn hàng"**.
3. Chọn số sao từ **`1` đến `5` sao** (hỗ trợ bước **`0.5` sao**: `1, 1.5, 2, ..., 5`), nhập nhận xét (không bắt buộc) rồi bấm **"Gửi đánh giá"**.
4. Mỗi đơn chỉ được đánh giá **1 lần** (chặn trùng trên cả giao diện và `firestore.rules`).
5. Quay lại **Khám phá**, mở trang quán hoặc đăng nhập **Chủ quán** (`pho@example.com` → tab **Quán ăn**) để xem **số sao trung bình** và **danh sách nhận xét** cập nhật trực tiếp.

---

## 4. Kiểm tra mã (tùy chọn khi sửa tiếp)

Chạy từ thư mục `do_an/`:

```powershell
flutter analyze
flutter test --concurrency=1
```
