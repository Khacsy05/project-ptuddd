# KẾ HOẠCH VÀ BÁO CÁO THỰC HIỆN DỰ ÁN CUỐI KỲ (TH5)
## MÔN HỌC: PHÁT TRIỂN ỨNG DỤNG DI ĐỘNG (65KTPM - NHÓM 01)

> **Đề tài:** Baller Discipline – Sổ tay Kỷ luật & Huấn luyện Bóng đá Cá nhân  
> **Nền tảng:** Flutter (Cross-platform) & Supabase Cloud (PostgreSQL 15, Auth, Storage)  
> **Mã nguồn GitHub:** `nhom01-65ktpm` | **Nhánh chính:** `nhom01-65ktpm`

---

## 📌 BẢNG ĐỐI CHIẾU CHECKLIST ĐÁNH GIÁ TH5

| TT | Yêu Cầu Checklist TH5 | Trạng Thái | Minh Chứng & Tài Liệu Đối Ứng |
|:---:|:---|:---:|:---|
| **1** | **Xây dựng kế hoạch thực hiện dự án dựa trên đề cương đã được thông qua** | **ĐÃ HOÀN THÀNH** | • Bảng kế hoạch tiến độ 8 tuần (Gantt Chart & Sprint Roadmap)<br>• Phân bổ vai trò & trách nhiệm 5 thành viên (Mục 1 & 2)<br>• Hồ sơ đề cương đã duyệt: `docs/baocao_doan.pdf` |
| **2** | **Thực hiện các nhiệm vụ, thu thập tài liệu, phát triển sản phẩm theo kế hoạch** | **ĐÃ HOÀN THÀNH** | • CSDL Cloud: `Database/supabase_schema.sql` (5 bảng + RLS)<br>• 5 bộ tài liệu đặc tả: `docs/*_SPEC.md`<br>• Sản phẩm hoàn thiện 5 Tab: `src/lib/` |
| **3** | **Hoàn thiện, trình bày và nộp sản phẩm cuối cùng đúng hạn** | **ĐÃ HOÀN THÀNH** | • Bộ test tự động: 19/19 Unit/Widget Tests đạt 100%<br>• Tài liệu báo cáo chính thức: `docs/baocao_doan.docx` & `.pdf`<br>• Kịch bản demo trình bày trước hội đồng (Mục 3) |
| **4** | **Cập nhật quá trình trên GitHub** | **ĐÃ HOÀN THÀNH** | • Lịch sử commit chuẩn hóa Conventional Commits<br>• Phân nhánh tính năng (`feature/*`) tránh xung đột<br>• Đồng bộ tài liệu `README.md` & `danhsachnhom.md` |

---

## 📅 1. KẾ HOẠCH THỰC HIỆN DỰ ÁN DỰA TRÊN ĐỀ CƯƠNG (CHECKLIST 1)

Kế hoạch phát triển dự án được thiết kế theo mô hình Agile/Scrum rút gọn trong thời gian 8 tuần:

```
Tuần 1-2 ──► Tuần 3-4 ──► Tuần 5-6 ──► Tuần 7 ──► Tuần 8
[Khảo sát &   [Phân hệ 1   [Phân hệ 3   [Phân hệ 5  [Kiểm thử,
 Kiến trúc     & Phân hệ 2  & Phân hệ 4  Thống kê    Tối ưu hóa,
 CSDL Cloud]   Cốt lõi]     Mở rộng]     & Nhắc lịch] Đóng gói nộp]
```

### Chi tiết kế hoạch từng giai đoạn (Milestones):

### Giai đoạn 1: Khảo sát, Thiết kế CSDL & Khung Kiến trúc (Tuần 1 - Tuần 2)
- **Mục tiêu:** Thống nhất nghiệp vụ quản lý rèn luyện bóng đá, thiết kế CSDL Cloud và cấu trúc dự án Flutter.
- **Đầu ra:**
  - File đề cương đồ án: `docs/baocao_doan.docx` và `docs/baocao_doan.pdf`.
  - Kịch bản CSDL: `Database/supabase_schema.sql` gồm 5 bảng quan hệ và chính sách Row Level Security (RLS).
  - Khởi tạo repo GitHub `nhom01-65ktpm` với cấu trúc Clean Architecture.

### Giai đoạn 2: Phát triển Phân hệ 1 & Phân hệ 2 Cốt lõi (Tuần 3 - Tuần 4)
- **Mục tiêu:** Xây dựng luồng xác thực cầu thủ và màn hình quản lý kỷ luật bài tập trung tâm (Dashboard).
- **Phân công & Đầu ra:**
  - **Nguyễn Minh Đức (Phân hệ 1):** Tích hợp Supabase Auth (Đăng nhập, Đăng ký, Đăng xuất, Quên mật khẩu) và màn hình Hồ sơ Cầu thủ.
  - **Nguyễn Khắc Sỹ (Phân hệ 2):** Xây dựng Dashboard Hero Hub, thanh lịch tuần trượt ngang 7 ngày, kho giáo án mẫu Preset Packs, bộ đếm chuỗi Streak liên tục và cúp vô địch.

### Giai đoạn 3: Phát triển Phân hệ 3 & Phân hệ 4 Mở rộng (Tuần 5 - Tuần 6)
- **Mục tiêu:** Bổ sung công cụ bấm giờ bài tập thực chiến và nhật ký ghi chép phong độ thi đấu.
- **Phân công & Đầu ra:**
  - **Bùi Đức Hiệp (Phân hệ 3):** Xây dựng bộ đếm giờ Drill Timer (đếm ngược, hiệp tập, giờ nghỉ), lưu vết tự động vào Supabase.
  - **Hà Văn Phong (Phân hệ 4):** Xây dựng màn hình Nhật ký trận đấu, đánh giá 1-5 sao, ghi nhận bàn thắng/kiến tạo và upload ảnh lên Supabase Storage bucket.

### Giai đoạn 4: Tích hợp Phân hệ 5 Thống kê & Nhắc nhở (Tuần 7)
- **Mục tiêu:** Trực quan hóa toàn bộ dữ liệu người dùng và tạo cơ chế nhắc nhở thông minh.
- **Phân công & Đầu ra:**
  - **Nguyễn Hồng Thái (Phân hệ 5):** Kết nối dữ liệu thời gian thực từ 3 bảng `habit_logs`, `training_drills_sessions`, `match_journals`; vẽ biểu đồ cột thể lực 7 ngày (`fl_chart`), lưới nhiệt Heatmap tháng và lập lịch thông báo (`flutter_local_notifications`).

### Giai đoạn 5: Kiểm thử, Tối ưu & Nộp Đồ án (Tuần 8)
- **Mục tiêu:** Viết Unit Test, tối ưu hiệu năng trên Chrome/Android và đóng gói sản phẩm nộp giảng viên.
- **Đầu ra:**
  - 19/19 Unit/Widget Tests pass 100%.
  - Báo cáo hoàn thiện nộp đúng hạn.

---

## 🛠️ 2. THỰC HIỆN NHIỆM VỤ & THU THẬP TÀI LIỆU (CHECKLIST 2)

### 2.1. Phân bổ công việc chi tiết cho 5 thành viên

| STT | Thành Viên | Vai Trò | Phân Hệ Phụ Trách | Sản Phẩm & Đầu Ra Chính |
|:---:|:---|:---:|:---|:---|
| 1 | **Nguyễn Khắc Sỹ** | **Trưởng nhóm** | **Phân hệ 2:** Giáo án Kỷ luật Bài tập & Dashboard (Tab 1) | • Dashboard 3 nhóm bài tập & Lịch tuần trượt ngang 7 ngày<br>• Tương tác nhanh (+/-) và lọc bài tập<br>• Kho giáo án mẫu Preset Packs<br>• Chuỗi Streak & Popup cúp vô địch<br>• Khung điều hướng 5 Tab toàn ứng dụng |
| 2 | **Nguyễn Minh Đức** | Thành viên | **Phân hệ 1:** Supabase Cloud Backend & Hồ sơ Cầu thủ (Tab 5) | • CSDL PostgreSQL 15 & Script RLS bảo mật<br>• Tối ưu kiểu dữ liệu `color_value BIGINT`<br>• Xác thực Supabase Auth trọn vẹn<br>• Quản lý Hồ sơ cầu thủ & Storage Avatar |
| 3 | **Bùi Đức Hiệp** | Thành viên | **Phân hệ 3:** Bộ đếm Phiên tập Huấn luyện (Drill Timer - Tab 2) | • Tab Phiên tập tích hợp trên thanh điều hướng<br>• Thư viện bài Drill phân loại theo 4 nhóm<br>• Đồng hồ bấm giờ Drill (Sets, Rest, Haptic)<br>• Tự động lưu vết Cloud số phút tập |
| 4 | **Hà Văn Phong** | Thành viên | **Phân hệ 4:** Nhật ký Trận đấu & Buổi tập (Match Journal - Tab 3) | • Quản lý nhật ký trận đấu/buổi tập<br>• Chấm điểm 1-5 sao, bàn thắng, kiến tạo<br>• Upload ảnh chụp sân bóng lên Storage<br>• Liên kết tự động dữ liệu sang Analytics |
| 5 | **Nguyễn Hồng Thái** | Thành viên | **Phân hệ 5:** Thống kê Phong độ & Nhắc lịch ra sân (Analytics - Tab 4) | • Realtime Analytics từ 100% dữ liệu Cloud thật<br>• Biểu đồ cột thể lực 7 ngày (`fl_chart`)<br>• Lưới nhiệt Heatmap mức độ chăm chỉ cả tháng<br>• Lập lịch thông báo ra sân (`flutter_local_notifications`) |

### 2.2. Tài liệu kỹ thuật đã thu thập & ban hành trong dự án
- `docs/BACKEND_AUTH_SPEC.md`: Đặc tả Backend, Auth, Schema CSDL và Storage.
- `docs/HABIT_DISCIPLINE_SPEC.md`: Đặc tả nghiệp vụ kỷ luật thói quen và Preset Packs.
- `docs/DRILL_TIMER_SPEC.md`: Đặc tả bộ đếm phiên tập bài drill.
- `docs/MATCH_JOURNAL_SPEC.md`: Đặc tả nhật ký trận đấu và upload hình ảnh.
- `docs/ANALYTICS_REMINDER_SPEC.md`: Đặc tả biểu đồ thống kê thể lực, Heatmap và Local Notifications.

---

## 🎯 3. HOÀN THIỆN, TRÌNH BÀY VÀ NỘP SẢN PHẨM (CHECKLIST 3)

### 3.1. Kết quả kiểm thử tự động (Automated Test Suite)
Dự án được bảo vệ bằng hệ thống 19 bài kiểm thử đơn vị và giao diện tự động (`flutter test`), bao quát 100% các phân hệ:
```bash
00:04 +19: All tests passed!
```
- **Phân hệ 1 & Khung 5 Tab:** Kiểm thử `MainNavigationScreen` chuyển tab mượt mà, giữ trạng thái và đồng bộ header.
- **Phân hệ 2:** Kiểm thử chuyển đổi JSON, logic lọc 3 nhóm, copyWith và dữ liệu hạt giống 9 bài tập mẫu.
- **Phân hệ 3:** Kiểm thử tính toán thời gian drill, chuyển hiệp và lưu session.
- **Phân hệ 4:** Kiểm thử model `match_journals`, điều kiện đánh giá phong độ cần cải thiện (1-2 sao) và sắp xếp ngày thi đấu.
- **Phân hệ 5:** Kiểm thử tính toán % kỷ luật ngày, mức độ nhiệt Heatmap (0-4), tổng hợp báo cáo KPIs và lọc lịch nhắc tập.

### 3.2. Kịch bản Demo Trình Bày Sản Phẩm (Demo Flow)
Khi trình bày trước giảng viên, nhóm sẽ thực hiện kịch bản theo luồng liền mạch sau:
1. **Đăng nhập & Hồ sơ Cầu thủ (Tab 5):** Đăng nhập bằng tài khoản Supabase, kiểm tra thông tin vị trí đá bóng (Tiền đạo/Tiền vệ), số áo và ảnh đại diện.
2. **Dashboard Kỷ luật Sân Cỏ (Tab 1):** Lướt thanh lịch 7 ngày, thực hiện tăng nhanh số cái tâng bóng/lít nước (+/-), kích hoạt Preset Pack giáo án mẫu và chứng kiến cúp vô địch khi đạt 100%.
3. **Thực hiện bài Drill Huấn Luyện (Tab 2):** Chọn bài tập chạy luồn cọc, bấm giờ đếm ngược, chuyển hiệp nghỉ, hoàn thành để hệ thống tự động ghi nhận số phút vào CSDL Cloud.
4. **Viết Nhật ký Trận Đấu (Tab 3):** Ghi chép trận đấu vừa tham gia, chấm 5 sao, ghi nhận 2 bàn thắng và 1 kiến tạo kèm tải ảnh sân cỏ.
5. **Thống kê Phong Độ Thời Gian Thực (Tab 4):** Mở Tab Thống kê, chỉ ra cột biểu đồ thể lực lập tức tăng tương ứng với số phút vừa tập ở Tab 2, ô nhiệt Heatmap hôm nay đổi sang màu xanh đậm và xem lịch nhắc nhở ra sân.

---

## 🚀 4. CẬP NHẬT QUÁ TRÌNH TRÊN GITHUB (CHECKLIST 4)

### 4.1. Quy ước làm việc và phân nhánh trên Git
- Nhánh chính: `nhom01-65ktpm` (bảo vệ, kiểm thử trước khi merge).
- Nhánh tính năng cá nhân:
  - `feature/sy-habit-discipline` (Nguyễn Khắc Sỹ)
  - `feature/duc-auth-profile` (Nguyễn Minh Đức)
  - `feature/hiep-drill-timer` (Bùi Đức Hiệp)
  - `feature/phong-match-journal` (Hà Văn Phong)
  - `feature/thai-analytics-reminder` (Nguyễn Hồng Thái)

### 4.2. Chuẩn hóa thông điệp Commit (Conventional Commits)
Tất cả các commit đều tuân thủ cấu trúc:
- `feat(nhom01-65ktpm): ...` (Thêm tính năng mới)
- `refactor(nhom01-65ktpm): ...` (Tối ưu cấu trúc, giao diện)
- `test(nhom01-65ktpm): ...` (Bổ sung bộ test tự động)
- `docs(nhom01-65ktpm): ...` (Cập nhật báo cáo, đề cương, kế hoạch)

### 4.3. Lệnh Git sẵn sàng đẩy toàn bộ tiến độ lên GitHub
```bash
# 1. Kiểm tra trạng thái thay đổi
git status

# 2. Thêm toàn bộ mã nguồn, tài liệu báo cáo và bộ test
git add .

# 3. Tạo commit đại diện cho cột mốc hoàn thành TH5
git commit -m "feat(nhom01-65ktpm): hoan thien toan dien project cuoi ky va ke hoach thuc hien theo de cuong TH5"

# 4. Đẩy mã nguồn lên kho chứa GitHub
git push origin nhom01-65ktpm
```

---
*Bản kế hoạch và báo cáo thực hiện TH5 được biên soạn và cam kết bởi tập thể 5 thành viên Nhóm 01 - 65KTPM.*
