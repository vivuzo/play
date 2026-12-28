# Phát hành Trong Veo

Chỉ chủ dự án bấm phát hành. Agent không bấm, không tạo Release, không chạm vào khóa ký.

## Làm một lần: khóa ký Android
1. Tải kho về máy Windows (Code > Download ZIP), giải nén, chạy `TAO-KHOA-KY.bat`. Máy cần Java 17 trở lên. Khóa nằm ở `C:\Users\<tên>\TrongVeo-Khoa-Ky`, ngoài thư mục mã nguồn.
2. Chép cả thư mục khóa ra hai nơi. **Mất khóa là không cập nhật được cho người đang dùng**, họ phải gỡ ra cài lại.
3. Settings > Environments, tạo môi trường `phat-hanh`. Ở Deployment branches and tags chọn Selected branches and tags, thêm `main`. Nên bật thêm Required reviewers, chọn tài khoản của anh: mỗi lần ký phải có anh bấm duyệt.
4. Trong môi trường đó thêm hai secret: `TV_KEYSTORE_B64` (nội dung `TV_KEYSTORE_B64.txt`) và `TV_KEYSTORE_PASS` (nội dung `TV_KEYSTORE_PASS.txt`).
5. Thêm `chung-thu.txt` vào gốc kho, nhánh `main`. Tệp chỉ có vân tay SHA-256 của khóa, công khai được. Công cụ tạo khóa mở sẵn trang GitHub đã điền nội dung.

Không gửi khóa hay mật khẩu vào chat, issue hoặc kho mã.

## Mỗi lần phát hành
1. Agent tăng `version` trong `package.json` và `package-lock.json`.
2. Agent viết lại `thay-doi.txt`: dòng đầu `# <phiên bản>`, dòng hai bắt đầu `- Bản thử nghiệm`, sau đó mỗi thay đổi một dòng `- ...`. Website lấy các dòng này làm "Có gì mới".
3. Gộp vào `main`, chờ workflow Windows và Android đạt.
4. Chủ dự án mở Actions > **Phát hành** > Run workflow, nhánh `main`. Mất khoảng một giờ.

| Việc trong workflow | Làm gì | Thấy khóa thật |
|---|---|---|
| `kiem` | Đúng nhánh, có `chung-thu.txt`, ghi chú đúng phiên bản, phiên bản chưa phát hành | Không |
| `windows`, `android` | Dựng và chạy đủ bài thử; ký thử bằng khóa tạm, mở bản chính thức trên máy ảo | Không |
| `ky` | Ký APK, đối chiếu vân tay với `chung-thu.txt`; sai thì dừng | Có |
| `dang` | Đăng Release `v<phiên bản>` kèm `.exe`, `.apk`, mã SHA-256 | Không |

- Máy ảo Android đôi khi sập: bấm Re-run failed jobs.
- `versionCode` tính từ số phiên bản (0.2.1 thành 2001), nên phiên bản sau luôn phải lớn hơn.
- Không đánh dấu Pre-release: website và phần báo bản mới bỏ qua loại này. "Bản thử nghiệm" ghi ở tiêu đề và dòng đầu mô tả.
- Website hiện nút tải ngay khi có Release, vì trang hỏi thẳng GitHub. Phần giới thiệu đổi khi workflow **Đồng bộ ứng dụng** của kho website chạy: lịch thực tế có thể trễ vài giờ, muốn nhanh thì bấm Run workflow.
