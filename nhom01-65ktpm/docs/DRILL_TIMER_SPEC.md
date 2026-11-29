# TÀI LIỆU ĐẶC TẢ KỸ THUẬT PHÂN HỆ 3: BỘ ĐẾM PHIÊN TẬP HUẤN LUYỆN (DRILL TIMER)

> **Dự án:** Baller Discipline – Sổ Tay Kỷ Luật & Huấn Luyện Bóng Đá Cá Nhân  
> **Học phần:** Phát triển ứng dụng trên thiết bị di động (PTUDDD - Flutter)  
> **Lớp:** 65KTPM - Nhóm 01  
> **Sinh viên phụ trách:** Bùi Đức Hiệp (Email: hieptop12@gmail.com)  
> **Phân hệ:** Bộ đếm Phiên tập Huấn luyện & Nhật ký Bấm giờ (Drill Timer & Cloud Log)  

---

## 1. Tổng Quan Phân Hệ

Phân hệ **Bộ đếm Phiên tập Huấn luyện (Drill Timer)** chịu trách nhiệm hỗ trợ cầu thủ thực hiện các bài tập thực chiến trên sân cỏ theo thời gian thực. Cung cấp đồng hồ bấm giờ đếm ngược chuyên nghiệp, quản lý hiệp tập (Sets), đếm thời gian nghỉ giữa hiệp, rung phản hồi và tự động ghi nhận số phút tập thực tế vào cơ sở dữ liệu Supabase Cloud.

### Các tính năng cốt lõi:
1. **Tích hợp Tab Chính (Tab 2 - Phiên tập):**
   - Đưa bộ đếm phiên tập lên thanh điều hướng chính của ứng dụng và liên kết lối tắt từ Dashboard Hero card.
2. **Kho Bài Tập Drill Bóng Đá Theo Nhóm:**
   - Phân loại rõ ràng: *Khởi động*, *Kỹ thuật bóng đá*, *Thể lực*, *Phục hồi*.
   - Cho phép tìm kiếm bài drill theo tên, tạo bài tập tùy chỉnh và xóa bài tập cá nhân.
3. **Màn Hình Đồng Hồ Bấm Giờ Huấn Luyện (Drill Timer Screen):**
   - Đồng hồ đếm ngược số phút và giây định dạng lớn dễ quan sát khi để điện thoại trên sân bóng.
   - Quản lý số hiệp tập (Sets) và tự động chuyển sang chế độ Nghỉ giữa hiệp (Rest Interval).
   - Hỗ trợ đầy đủ các nút điều khiển: *Bắt đầu*, *Tạm dừng*, *Làm lại*, *Bỏ qua nghỉ*, *Chuyển hiệp tiếp theo*.
   - Rung phản hồi (`HapticFeedback`) khi hết giờ hoặc chuyển hiệp.
4. **Lưu Vết Cloud Tự Động (`training_drills_sessions`):**
   - Sau khi hoàn thành phiên tập, dữ liệu số phút tập thực tế, tên bài tập, số hiệp được lưu tự động lên bảng `training_drills_sessions` của Supabase.
5. **Màn Hình Lịch Sử Phiên Tập (Drill History):**
   - Hiển thị danh sách các buổi tập đã hoàn thành, cho phép lọc theo 7 ngày qua, 30 ngày qua và xóa lịch sử.
6. **Đồng Bộ Sang Phân Hệ 5 (Analytics):**
   - Số phút tập luyện từ các phiên drill tự động tổng hợp vào Biểu đồ cột thể lực 7 ngày và KPIs tổng thời gian rèn luyện của cầu thủ.

---

## 2. Kiến Trúc Mã Nguồn

```text
nhom01-65ktpm/src/lib/features/drill_timer/
├── models/
│   ├── drill_item.dart           # Model bài tập Drill
│   └── drill_presets.dart        # Dữ liệu mẫu các bài tập chuẩn
├── services/
│   └── drill_repository.dart     # Quản lý danh sách drill và lưu Supabase
├── widgets/
│   └── add_drill_sheet.dart      # BottomSheet tạo bài tập tùy chỉnh
└── views/
    ├── drill_list_screen.dart    # Giao diện danh sách bài tập (Tab 2)
    ├── drill_timer_screen.dart   # Giao diện đồng hồ bấm giờ đếm ngược
    └── drill_history_screen.dart # Giao diện lịch sử các phiên tập
```

---

## 3. Lược Đồ CSDL Supabase (`training_drills_sessions`)

| Tên Cột | Kiểu Dữ Liệu | Ràng Buộc | Mô Tả |
| :--- | :--- | :--- | :--- |
| `id` | BIGINT | PRIMARY KEY (IDENTITY) | Mã phiên tập |
| `user_id` | UUID | REFERENCES auth.users(id) | Khóa ngoại cầu thủ |
| `drill_name` | TEXT | NOT NULL | Tên bài drill (Sút phạt, Dẫn bóng...) |
| `duration_minutes` | INT | NOT NULL | Số phút tập thực tế |
| `sets_completed` | INT | DEFAULT 1 | Số hiệp đã hoàn thành |
| `created_at` | TIMESTAMPTZ| DEFAULT NOW() | Thời điểm hoàn thành phiên tập |
