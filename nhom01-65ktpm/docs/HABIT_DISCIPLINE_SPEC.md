# TÀI LIỆU ĐẶC TẢ KỸ THUẬT PHÂN HỆ 2: GIÁO ÁN KỶ LUẬT BÀI TẬP & DASHBOARD ĐIỀU HÀNH

> **Dự án:** Baller Discipline – Sổ Tay Kỷ Luật & Huấn Luyện Bóng Đá Cá Nhân  
> **Học phần:** Phát triển ứng dụng trên thiết bị di động (PTUDDD - Flutter)  
> **Lớp:** 65KTPM - Nhóm 01  
> **Sinh viên phụ trách:** Nguyễn Khắc Sỹ (Trưởng nhóm)  
> **Phân hệ:** Giáo án Kỷ luật Bài tập & Dashboard Điều hành (Football Habits & Streak 🔥)  

---

## 1. Tổng Quan Phân Hệ

Phân hệ **Giáo án Kỷ luật Bài tập & Dashboard Điều hành** là "trái tim" của ứng dụng Baller Discipline. Phân hệ cung cấp không gian rèn luyện hàng ngày cho cầu thủ, cho phép quản lý mục tiêu bài tập theo 3 nhóm chuyên biệt (*Kỹ thuật bóng đá*, *Thể lực*, *Dinh dưỡng*), tương tác check-in tiến độ nhanh chóng, duy trì chuỗi ngày kỷ luật (Streak 🔥) và làm cầu nối dữ liệu đồng bộ với toàn bộ các phân hệ còn lại trong ứng dụng.

### Các tính năng cốt lõi:
1. **Kiến trúc Khung Điều Hướng 5 Tab (Main Navigation Shell):**
   - Thiết kế giao diện Dark Pitch Neon hiện đại quy tụ 5 phân hệ của 5 thành viên nhóm thành một thể thống nhất: *Kỷ luật*, *Phiên tập*, *Nhật ký*, *Thống kê*, *Hồ sơ*.
   - Quản lý trạng thái bằng `IndexedStack`, tự động đồng bộ và reload dữ liệu thời gian thực khi chuyển đổi tab.

2. **Thanh Lịch Tuần Nằm Ngang (Weekly Horizontal Calendar Strip):**
   - Hiển thị trực quan 7 ngày trong tuần hiện tại (Thứ 2 đến Chủ nhật) kèm chỉ số ngày trong tháng.
   - Hiển thị chấm xanh neon (`Dot Badge`) đánh dấu các ngày cầu thủ đã rèn luyện kỷ luật thành công.
   - Cho phép chạm để chọn bất kỳ ngày nào trong tuần để xem lại lịch sử hoặc thực hiện bù check-in.

3. **Dashboard Hero Hub & Chuỗi Ngày Rèn Luyện (Streak 🔥):**
   - Card trung tâm hiển thị huy hiệu ngọn lửa Streak đếm chuỗi ngày kỷ luật liên tục của cầu thủ.
   - Thanh tiến độ động (`Gradient Progress Bar`) và tỷ lệ % hoàn thành mục tiêu ngày.
   - Khẩu hiệu truyền cảm hứng thể thao (*"Kỷ luật tạo nên nhà vô địch"*).
   - Tích hợp 2 nút lối tắt nhanh: Chuyển sang Tab Thống kê (Phân hệ 5) và Mở Bộ đếm phiên tập (Phân hệ 3).

4. **Quản Lý Bài Tập Theo 3 Nhóm Chuyên Sâu:**
   - **Kỹ thuật bóng đá:** Tâng bóng cảm giác 2 chân, chuyền bóng bật tường 1 chạm, sút phạt góc hẹp, rê bóng dích dắc...
   - **Thể lực:** Chạy biến tốc (Interval Sprint), Plank & Cơ bụng cốt lõi (Core), Giãn cơ Foam Roller...
   - **Dinh dưỡng:** Uống đủ nước & bù điện giải, bổ sung protein phục hồi, ngủ đủ 8 tiếng...
   - Hỗ trợ cả 2 dạng: **Định lượng** *(số cái, km, phút, lít nước)* và **Định tính** *(check-in làm / chưa làm)*.

5. **Nút Tương Tác Nhanh Định Lượng (+ / -):**
   - Người dùng có thể chạm trực tiếp nút `(+)` hoặc `(-)` trên thẻ bài tập để tăng/giảm số lần tâng bóng (+50 cái), số km chạy (+0.5 km) hay lít nước (+0.25L).
   - Thanh tiến độ trên thẻ bài tập tự động cập nhật phần trăm và đổi trạng thái sang "Đã xong" khi đạt mốc mục tiêu.

6. **Thư Viện Gói Bài Tập Mẫu (Preset Packs Repository):**
   - Cung cấp sẵn các bộ giáo án huấn luyện bóng đá chuẩn:
     + *Gói Kỹ Năng Tiền Đạo Sát Thủ (Striker Finishing Pack)*
     + *Gói Thể Lực & Tranh Chấp Tiền Vệ Con Thoi (Box-to-Box Midfielder)*
     + *Gói Phục Hồi & Tái Tạo Cơ Sau Trận (Post-Match Recovery)*
   - Cầu thủ có thể chọn và thêm trọn bộ bài tập mẫu vào lịch trình cá nhân chỉ với một chạm.

7. **Bộ Lọc Tìm Kiếm & Status Filter Chips Realtime:**
   - Ô tìm kiếm bài tập theo tên tức thì (Live Search).
   - Thanh lọc nhanh theo 3 trạng thái: *Tất cả*, *⏳ Chưa tập*, *✅ Đã xong*.

8. **Hộp Thoại Chúc Mừng Vô Địch (Celebration Dialog):**
   - Khi cầu thủ hoàn thành 100% mục tiêu của ngày, hệ thống tự động hiển thị popup vinh danh với Cúp vàng và lời chúc mừng phong độ xuất sắc.

9. **Đồng Bộ Dữ Liệu Thời Gian Thực Lên Supabase Cloud (`HabitService`):**
   - Tự động seed bộ 9 bài tập chuẩn vào bảng `football_habits` khi người dùng đăng ký mới.
   - Ghi nhận lịch sử check-in vào bảng `habit_logs` theo định dạng ngày chuẩn (`yyyy-MM-dd`).
   - Tự động cung cấp dữ liệu tính toán sang Phân hệ 5 (Analytics) để vẽ Biểu đồ thể lực 7 ngày và Lưới nhiệt Heatmap cả tháng.

---

## 2. Kiến Trúc Mã Nguồn (Clean Architecture)

```text
nhom01-65ktpm/src/
├── lib/
│   ├── models/
│   │   ├── habit_model.dart              # Thực thể HabitModel, HabitCategory, HabitType
│   │   └── preset_repository.dart        # Thư viện giáo án mẫu (Preset Packs)
│   ├── services/
│   │   ├── habit_service.dart            # Dịch vụ Cloud Supabase CRUD habits & habit_logs
│   │   └── auth_service.dart             # Lấy thông tin người dùng hiện tại
│   └── screens/
│       ├── main_navigation_screen.dart   # Khung điều hướng 5 Tab chính
│       └── dashboard_screen.dart         # Màn hình Dashboard kỷ luật bài tập
└── test/
    ├── habit_discipline_test.dart        # Unit Test kiểm thử HabitModel, HabitService, Presets
    └── main_navigation_test.dart         # Widget Test kiểm thử điều hướng 5 Tab
```

---

## 3. Lược Đồ Dữ Liệu CSDL Supabase (PostgreSQL 15)

### 3.1. Bảng Bài Tập Kỷ Luật Thói Quen (`football_habits`)
| Tên Cột | Kiểu Dữ Liệu | Ràng Buộc | Mô Tả |
| :--- | :--- | :--- | :--- |
| `id` | BIGINT | PRIMARY KEY (IDENTITY) | Mã định danh bài tập |
| `user_id` | UUID | REFERENCES auth.users(id) | Khóa ngoại người dùng sở hữu |
| `title` | TEXT | NOT NULL | Tên bài tập (Tâng bóng, Chạy biến tốc...) |
| `category` | TEXT | NOT NULL | Phân loại: 'Kỹ thuật', 'Thể lực', 'Dinh dưỡng' |
| `target_value` | INT | NOT NULL DEFAULT 1 | Giá trị mục tiêu (500 cái, 5 km, 3 lít...) |
| `unit` | TEXT | NOT NULL DEFAULT 'lần' | Đơn vị: 'cái', 'km', 'phút', 'lít', 'bữa'... |
| `color_value` | BIGINT | DEFAULT 4280209793 | Mã màu Hex ARGB (Hỗ trợ 32-bit/64-bit) |
| `icon_name` | TEXT | DEFAULT 'sports_soccer' | Tên icon đại diện |
| `created_at` | TIMESTAMPTZ| DEFAULT NOW() | Thời điểm tạo bài tập |

### 3.2. Bảng Lịch Sử Check-in Kỷ Luật (`habit_logs`)
| Tên Cột | Kiểu Dữ Liệu | Ràng Buộc | Mô Tả |
| :--- | :--- | :--- | :--- |
| `id` | BIGINT | PRIMARY KEY (IDENTITY) | Mã bản ghi log |
| `habit_id` | BIGINT | REFERENCES football_habits(id) | Khóa ngoại bài tập |
| `user_id` | UUID | REFERENCES auth.users(id) | Khóa ngoại người dùng |
| `date` | DATE | NOT NULL DEFAULT CURRENT_DATE | Ngày rèn luyện (yyyy-MM-dd) |
| `is_completed` | BOOLEAN| NOT NULL DEFAULT FALSE | Trạng thái hoàn thành ngày |
| `actual_value` | INT | DEFAULT 0 | Giá trị thực hiện thực tế |
| `created_at` | TIMESTAMPTZ| DEFAULT NOW() | Thời điểm ghi nhận |
| **UNIQUE** | `(habit_id, date)` | | Đảm bảo mỗi bài tập chỉ có 1 log/ngày |

---

## 4. Thuật Toán Tính Chuỗi Ngày Kỷ Luật (Streak 🔥)

Chuỗi ngày kỷ luật liên tục ($S$) được tính toán tự động dựa trên bảng `habit_logs`:
1. Tập hợp các ngày có ít nhất một bài tập đạt `is_completed = true`:
   $$D_{completed} = \{ date \mid \exists log \in habit\_logs, log.is\_completed = true \}$$
2. Bắt đầu từ ngày hôm nay ($D_0$):
   - Nếu $D_0 \notin D_{completed}$, lùi về kiểm tra ngày hôm qua ($D_{-1}$).
3. Lặp lùi từng ngày liên tiếp ($D_{-k}$):
   - Nếu $D_{-k} \in D_{completed} \implies S = S + 1$.
   - Nếu $D_{-k} \notin D_{completed} \implies$ Dừng vòng lặp.

---

## 5. Kết Quả Kiểm Thử (Automated Test Coverage)

Toàn bộ các chức năng cốt lõi của phân hệ đều có bài kiểm thử tự động đạt tỷ lệ **100% Pass**:
- `habit_discipline_test.dart`:
  1. Kiểm tra chuyển đổi JSON của `HabitModel` hai chiều với Supabase.
  2. Kiểm tra hàm `categoryFromString` và sao chép đối tượng `copyWith`.
  3. Kiểm tra danh sách seed mặc định đầy đủ 9 bài tập chuẩn 3 nhóm.
  4. Kiểm tra kho giáo án mẫu `PresetRepository` nạp dữ liệu chính xác.
- `main_navigation_test.dart`:
  5. Kiểm tra hiển thị đầy đủ 5 Tab chuẩn và chuyển đổi mượt mà giữa các phân hệ.
