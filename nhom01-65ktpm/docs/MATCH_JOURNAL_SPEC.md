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
5. **Thông Tin Trận Đấu & Lịch Sử Đối Đầu (mở rộng v2):**
   - Ghi tên đối thủ (gợi ý từ các đối thủ đã gặp), tỉ số đội mình – đối thủ, sân nhà/sân khách, số phút thi đấu và vị trí đá trong trận.
   - Kết quả *Thắng / Hòa / Thua* tự suy ra từ tỉ số; kiểm tra bàn thắng + kiến tạo cá nhân không vượt số bàn của đội.
   - Nút **Đối đầu** trên thanh tiêu đề: danh sách đối thủ kèm thắng/hòa/thua; chạm tên đối thủ (trên thẻ nhật ký hoặc trong danh sách) để xem số trận, tỉ lệ thắng, bàn & kiến tạo cá nhân, sao trung bình, hiệu số đội và từng lần gặp.
   - Chỉ thống kê **theo từng đối thủ**; thống kê tổng vẫn thuộc Phân hệ 5.
6. **Thẻ Tình Huống Tự Đánh Giá (mở rộng v2):**
   - Chọn nhanh thẻ *Làm tốt* (Dứt điểm tốt, Pressing tốt, ...) và *Cần khắc phục* (Mất bóng, Chuyền hỏng, ...) cho cả trận đấu và buổi tập.
   - Ô **Lỗi lặp lại** đầu Tab 3: thẻ điểm yếu xuất hiện từ 2 lần trở lên trong 5 nhật ký gần nhất; chạm để lọc các nhật ký có lỗi đó.
   - Tìm kiếm theo tên đối thủ và theo thẻ.
7. **Thẻ Trận Đấu Chia Sẻ (mở rộng v2):**
   - Nút chia sẻ trên mỗi nhật ký mở thẻ tóm tắt: hai đội và tỉ số, kết quả, danh hiệu của trận (Hat-trick, Cú đúp, Giữ sạch lưới...), ảnh đại diện, tên, số áo, vị trí, sao, bàn, kiến tạo, số phút, tỉ lệ góp công bàn thắng, thành tích đối đầu, thẻ tình huống, nhận xét, ảnh sân làm nền. Có thể ẩn nhận xét và điểm cần cải thiện trước khi chia sẻ.
   - Chụp thẻ thành ảnh PNG (`RepaintBoundary`) và chia sẻ qua `share_plus`; trên web không hỗ trợ chia sẻ file thì tự tải ảnh về.

---

## 2. Kiến Trúc Mã Nguồn

```text
nhom01-65ktpm/src/
├── lib/
│   ├── models/
│   │   ├── match_journal.dart              # Thực thể MatchJournal (+ cột v2, kết quả, thẻ)
│   │   └── match_insights.dart             # Đối đầu theo đối thủ & thẻ lỗi lặp lại
│   ├── services/
│   │   └── match_journal_service.dart      # CRUD bảng match_journals & upload ảnh Storage
│   └── screens/
│       ├── match_journal_screen.dart       # Danh sách nhật ký (Tab 3), ô Lỗi lặp lại
│       ├── match_journal_form_screen.dart  # Form thêm / sửa: thông tin trận, thẻ tình huống
│       ├── match_head_to_head_sheet.dart   # Danh sách đối thủ & chi tiết đối đầu
│       └── match_share_sheet.dart          # Thẻ trận đấu + chia sẻ ảnh (share_plus)
└── test/
    ├── match_journal_test.dart             # Unit test Model & sắp xếp
    ├── match_journal_v2_test.dart          # Test v2: đối đầu, thẻ lặp lại, form, thẻ chia sẻ
    └── match_journal_legacy_test.dart      # Test lưu kiểu cũ khi CSDL chưa chạy migration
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
| `opponent` *(v2)* | TEXT | | Tên đội đối thủ |
| `score_for` *(v2)* | INT | CHECK (>= 0) | Bàn đội mình |
| `score_against` *(v2)* | INT | CHECK (>= 0) | Bàn đội đối thủ |
| `minutes_played` *(v2)* | INT | CHECK (0 - 150) | Số phút thi đấu |
| `position` *(v2)* | TEXT | | Vị trí đá trong trận |
| `is_home` *(v2)* | BOOLEAN | | Sân nhà (true) / sân khách (false) |
| `tags` *(v2)* | TEXT[] | NOT NULL DEFAULT '{}' | Thẻ tình huống tự đánh giá |

> **Nâng cấp CSDL đang chạy:** mở Supabase Dashboard → SQL Editor, chạy `Database/migrations/2026_12_match_journal_v2.sql` (chỉ thêm cột, chạy lại không lỗi). Nếu chưa chạy (ví dụ người làm không có quyền chủ sở hữu Supabase), app **vẫn lưu nhật ký bình thường** với các cột cũ và hiện dòng nhắc rằng đối thủ, tỉ số, số phút, vị trí, sân và thẻ tình huống chưa được lưu; chạy migration xong là tự hoạt động đầy đủ, không cần sửa code. Các cột cũ (`goals`, `assists`, `rating`) giữ nguyên nên Phân hệ 5 không bị ảnh hưởng.
