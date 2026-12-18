# Danh Sách Thành Viên & Phân Công Công Việc - Nhóm 01 (nhom01-65ktpm)

- **Lớp học phần / Lớp sinh hoạt:** 65KTPM
- **Tên đề tài / Ứng dụng:** Baller Discipline – Ứng dụng Sổ tay Kỷ luật & Huấn luyện Bóng đá Cá nhân *(Football Discipline & Training Tracker)*
- **Nền tảng công nghệ:** Flutter (Frontend Cross-Platform) & Supabase (PostgreSQL Cloud Backend, Auth, Storage)
- **Giảng viên hướng dẫn:** [Tên Giảng viên]

---

## 1. Bảng Thông Tin Thành Viên & Đánh Giá Đóng Góp

| STT | Họ và Tên | Mã Sinh Viên | Lớp Sinh Hoạt | Vai Trò | Phân Hệ Phụ Trách | Đóng Góp (%) | Email |
| :---: | :--- | :---: | :---: | :---: | :--- | :---: | :--- |
| 1 | **Nguyễn Khắc Sỹ** | [MSV 2] | 65KTPM | **Trưởng nhóm** | **Phân hệ 2:** Giáo án Kỷ luật Bài tập & Dashboard (Football Habits & Streak 🔥) + Kiến trúc Điều hướng Toàn ứng dụng (5 Tabs) | 100% | member2@example.com |
| 2 | **Nguyễn Minh Đức** | [MSV 1] | 65KTPM | Thành viên | **Phân hệ 1:** Supabase Cloud Backend & Hồ sơ Cầu thủ (Baller Profile & Auth) | 100% | member1@example.com |
| 3 | **Bùi Đức Hiệp** | [MSV 3] | 65KTPM | Thành viên | **Phân hệ 3:** Bộ đếm Phiên tập Huấn luyện (Drill Timer & Cloud Log) | 100% | hieptop12@gmail.com |
| 4 | **Hà Văn Phong** | [MSV 4] | 65KTPM | Thành viên | **Phân hệ 4:** Nhật ký Trận đấu & Buổi tập (Match Journal & Storage) | 100% | member4@example.com |
| 5 | **Nguyễn Hồng Thái** | 2351170619 | 65KTPM | Thành viên | **Phân hệ 5:** Thống kê Phong độ Cầu thủ & Nhắc lịch ra sân (Analytics & Reminders) | 100% | hongthai1372005@gmail.com |

---

## 2. Bảng Phân Công Công Việc Chi Tiết Từng Thành Viên

| Thành viên | Phân hệ phụ trách | Nội dung công việc & Tính năng chi tiết đã hoàn thành |
| :--- | :--- | :--- |
| **Nguyễn Khắc Sỹ**<br>*(Trưởng nhóm)* | **Phân hệ 2:<br>Giáo án Kỷ luật Bài tập & Dashboard Điều hành (Tab 1)** | • **Dashboard Kỷ luật 3 Nhóm & Lịch Tuần:** Thiết kế giao diện Dashboard quản lý bài tập theo 3 nhóm (Kỹ thuật, Thể lực, Dinh dưỡng) kèm thanh lịch tuần trượt ngang 7 ngày (T2 - CN).<br>• **Quản lý & Tương tác Thói quen:** Thêm/Sửa/Xóa bài tập định tính & định lượng; tích hợp nút chạm (+/-) tăng giảm nhanh chỉ số (tâng bóng, chạy km, số lít nước) và bộ lọc bài tập.<br>• **Kho Giáo Án Mẫu (Preset Packs):** Thư viện gói bài tập bóng đá chuẩn (Tiền đạo, Tiền vệ, Phục hồi) cho phép chọn áp dụng nhanh vào lịch tập.<br>• **Chuỗi Kỷ luật Sân cỏ (Streak 🔥):** Thuật toán tính chuỗi ngày rèn luyện liên tục và hiển thị popup cúp vô địch khi hoàn thành 100% mục tiêu ngày.<br>• **Đồng bộ Cloud & Điều hướng 5 Tab:** Lưu trữ dữ liệu check-in lên Supabase (`football_habits`, `habit_logs`) và hoàn thiện khung điều hướng 5 Tab cho toàn bộ ứng dụng. |
| **Nguyễn Minh Đức** | **Phân hệ 1:<br>Supabase Cloud Backend & Hồ sơ Cầu thủ** | • **Thiết kế CSDL Supabase (PostgreSQL 15):** Viết mã `Database/supabase_schema.sql` định nghĩa 5 bảng quan hệ (`player_profiles`, `football_habits`, `habit_logs`, `training_drills_sessions`, `match_journals`).<br>• **Bảo mật dữ liệu (Row Level Security - RLS):** Thiết lập chính sách bảo mật từng bảng đảm bảo người dùng chỉ truy cập dữ liệu của chính mình.<br>• **Chuẩn hóa kiểu dữ liệu Cloud:** Tối ưu cột `color_value BIGINT` hỗ trợ lưu mã màu Hex ARGB 32-bit/64-bit tránh tràn số nguyên Postgres.<br>• **Xác thực Cầu thủ (Supabase Auth):** Xây dựng luồng Đăng ký, Đăng nhập (Email/Password), Quên mật khẩu và Đăng xuất an toàn.<br>• **Màn hình Hồ sơ Cầu thủ (Tab 5 - Baller Profile):** Quản lý thẻ cầu thủ: Vị trí thi đấu (Tiền đạo, Tiền vệ, Hậu vệ, Thủ môn), Chân thuận, Số áo, Câu lạc bộ, Cập nhật ảnh đại diện lên Supabase Storage. |
| **Bùi Đức Hiệp** | **Phân hệ 3:<br>Bộ đếm Phiên tập Huấn luyện (Drill Timer & Cloud Log)** | • **Tích hợp Tab Chính (Tab 2 - Phiên tập):** Đưa bộ đếm phiên tập lên thanh điều hướng chính và tích hợp lối tắt từ Dashboard Hero card + Menu Avatar.<br>• **Thư viện Bài Drill Huấn luyện:** Danh sách bài tập phân loại theo nhóm (*Khởi động, Kỹ thuật, Thể lực, Phục hồi*), hỗ trợ tìm kiếm và tạo/xóa bài tập tùy chỉnh.<br>• **Đồng hồ bấm giờ Drill chuyên nghiệp:** Cơ chế đếm ngược thời gian tập, chuyển hiệp (Sets), đếm giờ nghỉ giữa hiệp, hỗ trợ nút Bắt đầu, Tạm dừng, Làm lại, Bỏ qua nghỉ kèm phản hồi rung.<br>• **Lưu vết Cloud:** Tự động ghi nhận số phút tập thực tế và số hiệp hoàn thành vào bảng `training_drills_sessions` trên Supabase.<br>• **Lịch sử phiên tập:** Màn hình xem, lọc và quản lý lịch sử tập luyện theo các mốc 7 ngày, 30 ngày. |
| **Hà Văn Phong** | **Phân hệ 4:<br>Nhật ký Trận đấu & Buổi tập (Match Journal & Storage)** | • **Màn hình Nhật ký Sân Cỏ (Tab 3):** Quản lý danh sách các trận đấu và buổi tập đã tham gia.<br>• **Thêm & Chỉnh sửa Nhật ký Thi đấu:** Phân loại *Trận đấu* / *Buổi tập*, chấm điểm phong độ cá nhân (1 - 5 ⭐), ghi nhận số bàn thắng ⚽ và số kiến tạo 👟.<br>• **Ghi chép Đánh giá Chuyên môn:** Soạn thảo nhận xét chiến thuật, điểm làm tốt, lỗi mất bóng cần khắc phục.<br>• **Tải ảnh Đám Mây:** Tích hợp chụp/chọn ảnh khoảnh khắc sân bóng và upload lưu trữ trực tiếp lên Supabase Storage bucket.<br>• **Liên kết dữ liệu tổng hợp:** Dữ liệu số trận, bàn thắng, kiến tạo và rating tự động kết nối sang Phân hệ 5 để hiển thị lên bảng thành tích cầu thủ.<br>• **Thông tin Trận đấu & Lịch sử Đối đầu:** Ghi đối thủ (gợi ý đội đã gặp), tỉ số, kết quả Thắng/Hòa/Thua tự suy ra, sân nhà/khách, số phút thi đấu, vị trí trong trận; màn hình Đối đầu thống kê thành tích riêng theo từng đối thủ (tỉ lệ thắng, bàn, kiến tạo, sao trung bình).<br>• **Thẻ Tình huống Tự đánh giá:** Gắn nhanh thẻ *Làm tốt* / *Cần khắc phục* cho mỗi trận/buổi tập; ô **Lỗi lặp lại** tự phát hiện lỗi xuất hiện từ 2 lần trong 5 nhật ký gần nhất.<br>• **Thẻ Trận đấu Chia sẻ:** Tạo ảnh tóm tắt trận (tỉ số, sao, bàn, kiến tạo, ảnh sân) và chia sẻ qua `share_plus` hoặc tải về máy.<br>• **CSDL & Kiểm thử:** Migration `Database/migrations/2026_12_match_journal_v2.sql` (chỉ thêm cột, không ảnh hưởng Phân hệ 5) và bộ test `match_journal_v2_test.dart`. |
| **Nguyễn Hồng Thái** | **Phân hệ 5:<br>Thống kê Phong độ Cầu thủ & Nhắc lịch ra sân (Analytics)** | • **Thống kê Thời Gian Thực (Realtime Analytics - Tab 4):** Kết nối trực tiếp với dữ liệu thực tế từ Supabase (`habit_logs`, `training_drills_sessions`, `match_journals`), loại bỏ hoàn toàn số liệu mẫu giả lập.<br>• **Biểu đồ Cột Thể Lực 7 Ngày (`fl_chart`):** Thể hiện trực quan tổng số phút rèn luyện và số bài drill/thói quen hoàn thành từng ngày từ T2 đến CN, tự động nhảy số khi người dùng check-in.<br>• **Lưới Nhiệt Kỷ Luật Cả Tháng (Monthly Heatmap Grid):** 5 cấp độ màu nhiệt hiển thị trực quan mức độ chăm chỉ từng ngày trong tháng tương tự GitHub Contribution Graph.<br>• **Báo Cáo Tổng Hợp KPIs:** Tổng phút tập tuần/tháng, số trận ra sân, bàn thắng, kiến tạo, điểm phong độ trung bình, tỷ lệ % kỷ luật và chuỗi Streak 🔥.<br>• **Thẻ Phân Tích Tuần & Lời Khuyên:** Tự động xác định Best Day và đưa ra lời khuyên huấn luyện theo chuỗi phong độ.<br>• **Lập Lịch Nhắc Ra Sân (`flutter_local_notifications`):** Hẹn giờ nhắc xách giày đi tập, giãn cơ, bù nước với bộ lọc danh mục và kiểm tra chuông thông báo. |

---

## 3. Kiến Trúc Ứng Dụng & Liên Kết Dữ Liệu 5 Phân Hệ

```
                               ┌────────────────────────────────────────────────────────┐
                               │       BALLER DISCIPLINE - MAIN NAVIGATION (5 TABS)     │
                               └───────────────────────────┬────────────────────────────┘
                                                           │
        ┌───────────────────┬──────────────────────────────┼──────────────────────────────┬───────────────────┐
        │                   │                              │                              │                   │
        ▼                   ▼                              ▼                              ▼                   ▼
    [TAB 1: KỶ LUẬT]   [TAB 2: PHIÊN TẬP]            [TAB 3: NHẬT KÝ]               [TAB 4: THỐNG KÊ]   [TAB 5: HỒ SƠ]
   Nguyễn Khắc Sỹ      Bùi Đức Hiệp                  Hà Văn Phong                   Nguyễn Hồng Thái    Nguyễn Minh Đức
   • Lịch tuần 7 ngày  • Danh sách Drill              • Danh sách trận đấu           • Biểu đồ cột 7 ngày • Thẻ cầu thủ
   • Thói quen 3 nhóm  • Timer đếm ngược/Hiệp        • Chấm 1-5 ⭐                   • Heatmap cả tháng   • Chân thuận, số áo
   • Tương tác (+/-)   • Lưu training_drills_sessions • Bàn thắng & kiến tạo         • KPIs tổng hợp      • Auth & Supabase
   • Chuỗi Streak 🔥   • Lối tắt từ Dashboard         • Upload ảnh Storage           • Nhắc lịch ra sân   • Avatar Storage
        │                   │                              │                              ▲
        │                   │                              │                              │
        │ (habit_logs)      │ (training_drills_sessions)   │ (match_journals)             │
        └───────────────────┴──────────────────────────────┴──────────────────────────────┘
                                                           │
                                   Đồng bộ dữ liệu thời gian thực lên
                                         SUPABASE POSTGRESQL 15
```

---

## 4. Hướng Dẫn Cài Đặt & Khởi Chạy Ứng Dụng

### Yêu cầu môi trường:
- Flutter SDK (phiên bản `>= 3.13.x`)
- Dart SDK (phiên bản `>= 3.0.0`)
- Công cụ phát triển: VS Code / Android Studio
- Thiết bị chạy thử: Chrome / Android Emulator / Thiết bị thật / iOS Simulator

### Các bước khởi chạy:
```bash
# 1. Di chuyển vào thư mục mã nguồn
cd nhom01-65ktpm/src

# 2. Cài đặt các thư viện phụ thuộc
flutter pub get

# 3. Chạy toàn bộ 19 bài kiểm thử đơn vị & tích hợp
flutter test

# 4. Khởi chạy ứng dụng
flutter run -d chrome
# hoặc chạy trên Android:
flutter run
```

---

## 5. Kế Hoạch & Tiến Độ Thực Hiện Dự Án Cuối Kỳ (TH5)

Kế hoạch chi tiết 8 tuần, phân rã công việc và đối chiếu 4 tiêu chí checklist của bài tập **TH5 - Xây dựng Project cuối kỳ theo đề cương** đã được ban hành đầy đủ tại:  
👉 **[docs/TH5_KE_HOACH_THUC_HIEN_DU_AN.md](file:///d:/BTCuoiKiMobile/project-ptuddd/nhom01-65ktpm/docs/TH5_KE_HOACH_THUC_HIEN_DU_AN.md)**

