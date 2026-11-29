# Dự Án Cuối Kỳ: Ứng Dụng Quản Lý Kỷ Luật & Luyện Tập Bóng Đá
*(Football Discipline & Training Tracker)*

> **Nhóm thực hiện:** Nhóm 1 - Lớp 65KTPM  
> **Học phần:** Phát triển ứng dụng trên thiết bị di động  
> **Nền tảng:** Flutter & Supabase  

---

## 📌 1. Giới thiệu Đề tài
Ứng dụng hỗ trợ các cầu thủ/người chơi bóng đá rèn luyện kỷ luật bản thân, theo dõi các bài tập kỹ thuật & thể lực hàng ngày, ghi chép nhật ký sau mỗi trận đấu/buổi tập, bấm giờ huấn luyện và thống kê phân tích phong độ cá nhân qua thời gian.

---

## 👥 2. Thành viên & Phân công công việc

| STT | Họ và Tên | Vai trò | Phân hệ phụ trách | Chi tiết chức năng đã hoàn thành |
|:---:|:---|:---:|:---|:---|
| 1 | **Nguyễn Khắc Sỹ** | **Trưởng nhóm** | **Phân hệ 2: Giáo án Kỷ luật Bài tập & Dashboard** *(Tab 1)* | • **Dashboard Kỷ luật & Lịch tuần:** Quản lý bài tập theo 3 nhóm (Kỹ thuật, Thể lực, Dinh dưỡng) kèm thanh lịch tuần trượt ngang 7 ngày.<br>• **Quản lý & Tương tác Thói quen:** Thêm/Sửa/Xóa bài tập, nút chạm (+/-) tăng giảm số cái/km/lít nước và bộ lọc bài tập.<br>• **Kho Giáo Án Mẫu (Preset Packs):** Thư viện gói bài tập chuẩn (Tiền đạo, Tiền vệ, Phục hồi cơ) chọn áp dụng nhanh.<br>• **Streak 🔥 & Popup Vô Địch:** Chuỗi ngày rèn luyện liên tục và popup cúp vô địch khi đạt 100% mục tiêu.<br>• **Đồng bộ Supabase & 5 Tab:** Lưu tiến độ vào bảng `football_habits`, `habit_logs` và khung điều hướng 5 Tab. |
| 2 | **Nguyễn Minh Đức** | Thành viên | **Phân hệ 1: Supabase Backend & Hồ sơ Cầu thủ** *(Tab 5)* | • **Database Schema:** Thiết kế 5 bảng CSDL trên Supabase PostgreSQL 15, tối ưu `color_value BIGINT`, cấu hình bảo mật RLS.<br>• **Supabase Auth:** Đăng nhập, Đăng ký (Email/Password), Quên mật khẩu, Đăng xuất.<br>• **Baller Profile:** Quản lý thông tin cầu thủ (vị trí, chân thuận, số áo, câu lạc bộ) và upload ảnh đại diện lên Storage. |
| 3 | **Bùi Đức Hiệp** | Thành viên | **Phân hệ 3: Bộ đếm Phiên tập Huấn luyện (Drill Timer)** *(Tab 2)* | • **Tích hợp Tab Phiên tập:** Đưa lên thanh điều hướng chính và lối tắt từ Dashboard Hero card + Menu Avatar.<br>• **Đồng hồ bấm giờ Drill:** Đếm ngược thời gian, chuyển hiệp tập (Sets), đếm giờ nghỉ giữa hiệp, rung phản hồi.<br>• **Lưu vết Cloud:** Lưu tự động số phút tập thực tế vào bảng `training_drills_sessions` trên Supabase.<br>• **Lịch sử Drill:** Xem, lọc theo 7 ngày / 30 ngày và quản lý danh sách bài drill. |
| 4 | **Hà Văn Phong** | Thành viên | **Phân hệ 4: Nhật ký Trận đấu & Buổi tập (Match Journal)** *(Tab 3)* | • **Ghi chép Nhật ký:** Thêm/Sửa/Xóa nhật ký sau trận đấu/buổi tập.<br>• **Đánh giá Chuyên môn:** Chấm điểm phong độ 1 - 5 ⭐, ghi nhận số bàn thắng ⚽, kiến tạo 👟 và nhận xét sau trận.<br>• **Upload Ảnh Sân Bóng:** Tải ảnh khoảnh khắc thi đấu lên Supabase Storage bucket.<br>• **Liên kết KPIs:** Tự động đẩy số liệu trận đấu sang Phân hệ 5 (Analytics). |
| 5 | **Nguyễn Hồng Thái** | Thành viên | **Phân hệ 5: Thống kê Phong độ & Nhắc lịch ra sân (Analytics)** *(Tab 4)* | • **Realtime Analytics:** Đồng bộ 100% dữ liệu thực từ `habit_logs`, `training_drills_sessions`, `match_journals`.<br>• **Biểu đồ Cột Thể lực 7 Ngày (`fl_chart`):** Thể hiện số phút rèn luyện và số bài drill/thói quen từng ngày.<br>• **Lưới Nhiệt Heatmap Tháng:** 5 cấp độ màu hiển thị mức độ chăm chỉ từng ngày tương tự GitHub Contribution.<br>• **Báo cáo KPIs:** Tổng phút tập tuần/tháng, số trận, bàn thắng, kiến tạo, điểm trung bình, Streak 🔥.<br>• **Lập Lịch Nhắc Ra Sân (`flutter_local_notifications`):** Hẹn giờ nhắc xách giày đi tập, giãn cơ, bù nước. |

Chi tiết hơn xem tại: [danhsachnhom.md](./danhsachnhom.md)

---

## 📂 3. Cấu trúc thư mục

```text
nhom01-65ktpm/
├── docs/                # Chứa tài liệu báo cáo, đề cương (PDF/Word)
├── danhsachnhom.md      # Chi tiết danh sách và phân công công việc
├── README.md            # Tài liệu tổng quan dự án (file này)
└── src/                 # Mã nguồn ứng dụng Flutter
    ├── lib/             # Mã nguồn chính (Dart)
    ├── android/         # Cấu hình dự án cho Android
    ├── ios/             # Cấu hình dự án cho iOS
    └── pubspec.yaml     # Cấu hình thư viện và tài nguyên
```

---

## 🚀 4. Hướng dẫn Dành Cho Thành Viên Khi Pull Về

### Yêu cầu trước khi chạy:
- Đã cài đặt **Flutter SDK** (khuyến nghị phiên bản `>= 3.13.x`).
- Đã cài đặt công cụ lập trình: **VS Code** (khuyên dùng) hoặc **Android Studio** kèm theo Flutter extension.
- Thiết bị chạy thử: **Android Emulator**, **Thiết bị thật (bật USB Debugging)**, hoặc **Chrome / Windows**.

### Các bước cài đặt và khởi chạy:

1. **Mở terminal và di chuyển vào thư mục mã nguồn (`src`)**:
   ```bash
   cd nhom01-65ktpm/src
   ```

2. **Tải các gói thư viện (Dependencies)**:
   ```bash
   flutter pub get
   ```

3. **Kiểm tra thiết bị kết nối**:
   ```bash
   flutter devices
   ```

4. **Khởi chạy ứng dụng**:
   ```bash
   flutter run
   ```

---

## ⚠️ 5. Quy Ước Làm Việc Nhóm Với Git (Rất quan trọng)

Để tránh **xung đột code (merge conflict)** và giữ repo sạch sẽ:

1. **Không commit đè trực tiếp lên nhánh chính khi chưa trao đổi:**
   * Mỗi thành viên tạo một branch riêng khi làm chức năng của mình:
     ```bash
     git checkout -b feature/<ten-thanh-vien>-<ten-chuc-nang>
     # Ví dụ: git checkout -b feature/duc-auth-profile
     ```
   * Sau khi hoàn thiện tính năng và test chạy ổn định, tạo Pull Request hoặc xin ý kiến trưởng nhóm để merge vào nhánh chính.

2. **Luôn cập nhật code mới nhất trước khi làm việc:**
   * Đầu mỗi buổi làm việc, chuyển về nhánh chính và pull code mới:
     ```bash
     git checkout nhom01-65ktpm
     git pull origin nhom01-65ktpm
     ```
   * Sau đó merge/rebase vào nhánh tính năng của bạn.

3. **Không đẩy các file rác / build cache:**
   * Tuyệt đối không commit các thư mục `build/`, `.dart_tool/`, `.idea/`, file `.env` hoặc file tạm không cần thiết.
   * Trước khi `git add .`, luôn kiểm tra lại trạng thái bằng `git status`.

4. **Khi thêm thư viện mới vào `pubspec.yaml`:**
   * Thông báo lên nhóm Zalo/chat để các thành viên khác biết và chạy lại lệnh `flutter pub get` sau khi pull.

---

## 📋 6. Kế Hoạch & Tiến Độ Thực Hiện Đề Cương Dự Án (TH5 Checklist)

Dự án đáp ứng đầy đủ 4 yêu cầu của bài tập **TH5 - Xây dựng Project cuối kỳ theo đề cương**:

| Checklist TH5 | Mô Tả & Tiến Độ Thực Hiện | Tài Liệu & Minh Chứng |
|:---|:---|:---|
| **1. Kế hoạch thực hiện theo đề cương** | Lập lộ trình 8 tuần (Milestones/Gantt), phân rã 5 phân hệ tương ứng 5 Tab điều hướng. | [Kế hoạch TH5](file:///d:/BTCuoiKiMobile/project-ptuddd/nhom01-65ktpm/docs/TH5_KE_HOACH_THUC_HIEN_DU_AN.md)<br>[Đề cương đồ án](file:///d:/BTCuoiKiMobile/project-ptuddd/nhom01-65ktpm/docs/baocao_doan.pdf) |
| **2. Thu thập tài liệu & Phát triển sản phẩm** | Thiết kế CSDL Supabase (`supabase_schema.sql`), viết 5 bộ đặc tả kỹ thuật và hoàn thiện toàn bộ mã nguồn. | [Thư mục Docs](file:///d:/BTCuoiKiMobile/project-ptuddd/nhom01-65ktpm/docs)<br>[Database Schema](file:///d:/BTCuoiKiMobile/project-ptuddd/nhom01-65ktpm/Database/supabase_schema.sql) |
| **3. Hoàn thiện, trình bày & Nộp đúng hạn** | Xây dựng bộ kiểm thử 19/19 Unit/Widget Tests pass 100%, chuẩn bị kịch bản demo sản phẩm liền mạch. | [Bộ Test Tự Động](file:///d:/BTCuoiKiMobile/project-ptuddd/nhom01-65ktpm/src/test)<br>[Báo cáo Đồ án DOCX](file:///d:/BTCuoiKiMobile/project-ptuddd/nhom01-65ktpm/docs/baocao_doan.docx) |
| **4. Cập nhật quá trình trên GitHub** | Chuẩn hóa Conventional Commits, phân nhánh tính năng độc lập, đồng bộ đầy đủ tiến độ repo. | [Lịch sử Commits](https://github.com/)<br>[Danh Sách Nhóm](file:///d:/BTCuoiKiMobile/project-ptuddd/nhom01-65ktpm/danhsachnhom.md) |

