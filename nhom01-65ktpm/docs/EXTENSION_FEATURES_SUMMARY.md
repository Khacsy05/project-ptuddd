# Tổng Hợp 3 Chức Năng Mở Rộng — Baller Discipline

> **Nhánh phát triển:** `feature/nhom01-65ktpm/ai-coach` *(đã tích hợp sẵn 2 phân hệ trước từ `nhom01-65ktpm`)*  
> **Vị trí mở trên app:** **Tab 5 (`Hồ sơ`)** → kéo xuống dưới mục *Cài Đặt Lịch Nhắc Nhở Ra Sân* (`ExtensionHubSection`).  
> **Kiểm thử:** `flutter test --no-pub` đạt **73/73 tests passed**.

---

## 1. Sổ Tay Thể Trạng & Chấn Thương (`Body & Injury Log`)
- **Chỉ số cơ thể:** Ghi cân nặng, chiều cao, giờ ngủ, độ sẵn sàng (1–5), ghi chú; tự tính **BMI** & phân loại thể trạng.
- **Nhật ký chấn thương:** Thêm/sửa/xóa chấn thương (vùng đau, mức độ, ngày, ghi chú điều trị), lọc trạng thái và nút **Đánh dấu đã hồi phục**.
- **Mã nguồn & SQL:** `src/lib/features/body_injury/`, `Database/body_injury_schema.sql` (`body_metric_logs`, `injury_logs`).

## 2. Bảng Chiến Thuật & Sơ Đồ Đội Hình 2D (`Tactical Board`)
- **Sân bóng 2D tương tác:** Vẽ bằng `CustomPainter`, hỗ trợ **5v5 / 7v7 / 11v11** với 9 sơ đồ mẫu.
- **Chỉnh sửa trực quan:** Kéo thả vị trí cầu thủ trên sân, chạm để đánh dấu vị trí bản thân, thêm/bớt tối đa 5 đối thủ, ghi chú chiến thuật, tìm kiếm & lọc sơ đồ.
- **Mã nguồn & SQL:** `src/lib/features/tactical_board/`, `Database/tactical_board_schema.sql` (`tactical_boards`).

## 3. Trợ Lý HLV Ảo (`AI Football Coach`)
- **Tư vấn cá nhân hóa:** Tự đọc ngữ cảnh cầu thủ (vị trí, BMI, độ sẵn sàng, chấn thương, sơ đồ, phong độ trận đấu, phút drill tuần).
- **Hybrid AI (an toàn cho cả nhóm):**
  - **`AI Cloud`:** Gọi Supabase Edge Function `ai-coach` dùng `GEMINI_API_KEY` đặt tập trung trên server Supabase (`gemini-3.5-flash-lite`).
  - **`Smart Coach`:** Tự động dự phòng nội bộ khi mất mạng/hết quota, luôn ưu tiên cảnh báo an toàn nếu đang có chấn thương.
- **Mã nguồn, SQL & Edge Function:** `src/lib/features/ai_coach/`, `Database/ai_coach_schema.sql` (`coach_messages`), `Database/supabase_functions/ai-coach/index.ts`.

---

## Tính Tương Thích & Hướng Dẫn Thành Viên Khi Pull
- **Không xung đột:** Không sửa 5 tab chính (`main_navigation_screen.dart`), `pubspec.yaml`, `.env`, `.env.example`, hay `supabase_schema.sql`; chỉ chèn 3 dòng gắn `ExtensionHubSection` vào `profile_screen.dart`.
- **Cách chạy sau khi merge vào `nhom01-65ktpm`:**
  1. `git pull origin nhom01-65ktpm`
  2. Tại `nhom01-65ktpm/src`, chạy `flutter pub get` (nếu cần) rồi `flutter run` — **không cần tự thêm Gemini API key vào `.env`**.
  3. Mở **Tab Hồ sơ** để sử dụng cả 3 chức năng mới.
