# Phòng 404 — Minigame 2D Pixel Kinh Dị Giải Đố (Godot 4.3)

Bản chơi thử (Vertical Slice) 1 căn phòng khóa kín sử dụng **Godot 4.3**:
- Ánh sáng 2D (`PointLight2D` đèn pin cầm tay + đèn đỏ nhấp nháy).
- Nhân vật di chuyển 4 hướng (phím D-Pad cảm ứng trên điện thoại & WASD trên PC).
- Tương tác vật phẩm: Nhật ký, Bức tranh cô bé, Két sắt khóa 3 số, Cửa thoát.
- Âm thanh retro tổng hợp bằng code (`AudioStreamGenerator`) — không cần file ngoài.

## Cách build file `.apk` qua GitHub Actions
1. Tạo một repository mới trên GitHub (ví dụ `phong-404-game`).
2. Upload toàn bộ thư mục `HorrorEscapeGame` (hoặc các file bên trong `HorrorEscapeGame`) lên nhánh `main` — đảm bảo giữ nguyên thư mục `.github/workflows/build-godot-apk.yml` ở thư mục gốc của repo.
3. Vào tab **Actions** trên GitHub để xem workflow **Build Godot Horror APK** tự động chạy.
4. Khi hoàn tất, tải artifact **`phong-404-horror-apk`** để lấy file `Phong404.apk` và cài lên Android.
