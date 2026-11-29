# TÀI LIỆU ĐẶC TẢ KỸ THUẬT PHÂN HỆ 4: NHẬT KÝ TRẬN ĐẤU & BUỔI TẬP (MATCH JOURNAL)

> **Dự án:** Baller Discipline – Sổ Tay Kỷ Luật & Huấn Luyện Bóng Đá Cá Nhân  
> **Học phần:** Phát triển ứng dụng trên thiết bị di động (PTUDDD - Flutter)  
> **Lớp:** 65KTPM - Nhóm 01  
> **Sinh viên phụ trách:** Hà Văn Phong  
> **Phân hệ:** Nhật ký Trận đấu & Buổi tập (Match Journal & Storage)  

---

## 1. Tổng Quan Phân Hệ

Phân hệ **Nhật ký Trận đấu & Buổi tập (Match Journal)** là nơi cầu thủ tự đánh giá, đúc rút kinh nghiệm sau mỗi lần ra sân thi đấu hoặc hoàn thành buổi tập chiến thuật. Phân hệ giúp lưu trữ phong độ thi đấu, số bàn thắng, số đường kiến tạo, ghi chú nhận xét chiến thuật và hình ảnh khoảnh khắc sân cỏ lên Supabase Storage.

### Các tính năng cốt lõi:
1. **Màn Hình Quản Lý Nhật Ký Sân Cỏ (Tab 3):**
   - Danh sách các bài viết nhật ký sau trận được sắp xếp theo trình tự thời gian mới nhất.
   - Hiển thị tóm tắt: Ngày ra sân, Loại trận (Trận đấu / Buổi tập), Đánh giá số sao (1 - 5 ⭐), Số bàn thắng ⚽ và kiến tạo 👟.
2. **Soạn Thảo & Chỉnh Sửa Nhật Ký:**
   - Phân loại rõ ràng: *Trận đấu* (đối kháng tính điểm) hoặc *Buổi tập* (chia đội đấu tập).
   - Chấm điểm phong độ cá nhân theo thang đo từ **1 đến 5 ⭐**.
   - Ghi nhận thông số chuyên môn cá nhân: Số bàn thắng ghi được, số kiến tạo thành bàn.
   - Soạn thảo nhận xét chuyên sâu: *"Pha bóng nào xử lý tốt? Tình huống nào bị mất bóng/mất tập trung cần sửa?"*.
3. **Tải Ảnh Đám Mây Lên Supabase Storage:**
   - Tích hợp chọn ảnh từ thư viện hoặc chụp ảnh sân bóng trực tiếp.
   - Tải tệp hình ảnh lên Supabase Storage bucket (`match-photos`), lưu đường link public URL vào CSDL.
4. **Đồng Bộ Tự Động Sang Phân Hệ 5 (Analytics):**
   - Số trận đấu, tổng bàn thắng, tổng kiến tạo và điểm phong độ trung bình được tự động cung cấp cho Phân hệ 5 để hiển thị lên thẻ KPIs thành tích cầu thủ.

---

## 2. Kiến Trúc Mã Nguồn

```text
nhom01-65ktpm/src/
├── lib/
│   ├── models/
│   │   └── match_journal_model.dart     # Thực thể MatchJournalModel
│   ├── services/
│   │   └── match_journal_service.dart   # Dịch vụ CRUD bảng match_journals & upload ảnh Storage
│   └── screens/
│       ├── match_journal_screen.dart    # Giao diện danh sách nhật ký (Tab 3)
│       └── match_journal_form_screen.dart# Form thêm mới / chỉnh sửa nhật ký
└── test/
    └── match_journal_test.dart          # Bộ Unit Test kiểm thử Model & logic nhật ký
```

---

## 3. Lược Đồ CSDL Supabase (`match_journals`)

| Tên Cột | Kiểu Dữ Liệu | Ràng Buộc | Mô Tả |
| :--- | :--- | :--- | :--- |
| `id` | BIGINT | PRIMARY KEY (IDENTITY) | Mã bài viết nhật ký |
| `user_id` | UUID | REFERENCES auth.users(id) | Khóa ngoại cầu thủ |
| `date` | DATE | NOT NULL DEFAULT CURRENT_DATE | Ngày ra sân (yyyy-MM-dd) |
| `match_type` | TEXT | NOT NULL DEFAULT 'Trận đấu' | 'Trận đấu' hoặc 'Buổi tập' |
| `rating` | INT | CHECK (rating >= 1 AND rating <= 5) | Đánh giá phong độ 1 - 5 ⭐ |
| `goals` | INT | DEFAULT 0 | Số bàn thắng ghi được |
| `assists` | INT | DEFAULT 0 | Số đường kiến tạo |
| `review_content`| TEXT | | Nhận xét chuyên môn sau trận |
| `image_url` | TEXT | | Link ảnh sân bóng từ Supabase Storage |
| `created_at` | TIMESTAMPTZ| DEFAULT NOW() | Thời điểm tạo nhật ký |
