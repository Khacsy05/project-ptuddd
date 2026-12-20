# Sổ tay Thể trạng & Chấn thương (Body & Injury Log) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Thêm phân hệ Sổ tay Thể trạng & Chấn thương (theo dõi cân nặng, chiều cao, BMI, giấc ngủ, độ sẵn sàng ra sân và nhật ký hồi phục chấn thương) đồng bộ lên Supabase mà không đụng chạm hay gây xung đột mã nguồn của 5 thành viên khác.

**Architecture:** Toàn bộ mã nguồn Dart mới được cô lập trong `nhom01-65ktpm/src/lib/features/body_injury/` theo mô hình `models / services / views / widgets`, kèm widget lối vào dùng chung `nhom01-65ktpm/src/lib/features/extensions/extension_hub_section.dart` và file SQL riêng `nhom01-65ktpm/Database/body_injury_schema.sql`. Kết nối vào app hiện tại chỉ chạm đúng 2 dòng trong `profile_screen.dart`, giữ nguyên hoàn toàn cấu trúc 5 tab và mọi màn hình của các thành viên khác.

**Tech Stack:** Flutter (Dart `>=3.0.0`, Material 3, Neon Pitch Dark UI), Supabase PostgreSQL (`supabase_flutter: ^2.8.0`), `flutter_test`.

**Spec:** `nhom01-65ktpm/docs/superpowers/specs/2026-12-20-body-injury-log-design.md`

## Global Constraints
- Không thêm hoặc chỉnh sửa bất kỳ dependency nào trong `nhom01-65ktpm/src/pubspec.yaml`.
- Không sửa `nhom01-65ktpm/Database/supabase_schema.sql`, `main_navigation_screen.dart`, `dashboard_screen.dart`, `match_journal_screen.dart`, `analytics_screen.dart`, `reminder_screen.dart`, hoặc `nhom01-65ktpm/src/lib/features/drill_timer/*`.
- 100% file mới/sửa đổi phải nằm trong `nhom01-65ktpm/`; mọi lệnh `git add` phải chỉ định đường dẫn cụ thể bên trong `nhom01-65ktpm/` (tuyệt đối không dùng `git add .` ở root).
- Không commit lên `main` hoặc nhánh của thành viên khác; làm việc trên nhánh mới tạo từ `nhom01-65ktpm`.
- Mỗi task đều phải vượt qua `flutter analyze` và `flutter test`, sau đó `git commit` theo cú pháp `feat(nhom01-65ktpm): ...`.

## Review Focus
- Cân nặng hoặc chiều cao `<= 0` truyền vào `BodyMetricLog.bmi` -> phải trả về `0.0` và `bmiCategory == 'Chưa xác định'`, không trả về `Infinity` hoặc `NaN` (pin ở Task 2).
- Dữ liệu JSON từ Supabase thiếu hoặc `null` ở `recovered_date`, `note`, `recovery_note` -> `fromJson` phải parse an toàn về `null` hoặc `''`, không ném `TypeError` (pin ở Task 2).
- Đổi trạng thái chấn thương giữa `'Đang hồi phục'` và `'Đã hồi phục'` -> `markRecovered` phải gán `recoveredDate`, còn khi chuyển lại `'Đang hồi phục'` thì `toJson()` phải gửi `'recovered_date': null` để xóa ngày cũ (pin ở Task 2 & Task 3).
- Gọi `BodyInjuryService` khi `Supabase.instance` chưa khởi tạo (`client == null`) hoặc chưa đăng nhập -> phải ném `StateError` rõ ràng thay vì crash `LateInitializationError`, và UI hiển thị thông báo lỗi thử lại an toàn (pin ở Task 3 & Task 4).
- Nhập form với giá trị sai miền (cân nặng `< 25` hoặc `> 200`, chiều cao `< 100` hoặc `> 230`, giờ ngủ `> 24`, tên chấn thương rỗng) -> phải chặn lưu và hiện thông báo tiếng Việt hợp lệ trên UI (pin ở Task 4).

---

### Task 1: Tạo nhánh mới & Script SQL Supabase (`body_injury_schema.sql`)

**Files:**
- Create: `nhom01-65ktpm/Database/body_injury_schema.sql`

**Interfaces:**
- Produces SQL tables: `public.body_metric_logs`, `public.injury_logs` (với RLS `FOR ALL TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id)`).

- [ ] **Step 1: Tạo nhánh tính năng mới từ `nhom01-65ktpm`**

Run:
```powershell
git checkout nhom01-65ktpm
git checkout -b feature/nhom01-65ktpm/body-injury-log
```
Expected: `Switched to a new branch 'feature/nhom01-65ktpm/body-injury-log'`

- [ ] **Step 2: Viết file `nhom01-65ktpm/Database/body_injury_schema.sql`**

Định nghĩa hai bảng `public.body_metric_logs` (cột: `id`, `user_id`, `recorded_date`, `weight_kg`, `height_cm`, `readiness_score`, `sleep_hours`, `note`, `created_at`) và `public.injury_logs` (cột: `id`, `user_id`, `title`, `body_part`, `severity`, `status`, `injured_date`, `recovered_date`, `recovery_note`, `created_at`), kèm `CHECK` constraints, `ENABLE ROW LEVEL SECURITY`, và 2 policy sở hữu theo `auth.uid() = user_id`.

- [ ] **Step 3: Kiểm tra không chạm file của thành viên khác và commit**

Run:
```powershell
git status
git add nhom01-65ktpm/Database/body_injury_schema.sql nhom01-65ktpm/docs/superpowers/specs/2026-12-20-body-injury-log-design.md nhom01-65ktpm/docs/superpowers/plans/2026-12-20-body-injury-log.md
git commit -m "feat(nhom01-65ktpm): add Supabase schema and plan docs for body injury log"
```
Expected: Chỉ có `nhom01-65ktpm/Database/body_injury_schema.sql` trong commit; `supabase_schema.sql` hoàn toàn không thay đổi. *(Người dùng chạy nội dung SQL này trên Supabase SQL Editor của dự án trước khi test thật trên thiết bị.)*

---

### Task 2: Models `BodyMetricLog` & `InjuryLog` (TDD)

**Files:**
- Create: `nhom01-65ktpm/src/lib/features/body_injury/models/body_metric_log.dart`
- Create: `nhom01-65ktpm/src/lib/features/body_injury/models/injury_log.dart`
- Test: `nhom01-65ktpm/src/test/body_injury_model_test.dart`

**Interfaces:**
- Produces in `body_metric_log.dart`:
  - `class BodyMetricLog`: fields `final int? id`, `final String userId`, `final DateTime recordedDate`, `final double weightKg`, `final double heightCm`, `final int readinessScore`, `final double sleepHours`, `final String note`.
  - Getters: `double get bmi`, `String get bmiCategory`, `String get dateIso`, `String get dateLabel`.
  - Methods: `factory BodyMetricLog.fromJson(Map<String, dynamic> json)`, `Map<String, dynamic> toJson()`, `BodyMetricLog copyWith(...)`.
- Produces in `injury_log.dart`:
  - Constants: `kInjuryBodyParts`, `kInjurySeverities`, `kInjuryStatuses`.
  - `class InjuryLog`: fields `final int? id`, `final String userId`, `final String title`, `final String bodyPart`, `final String severity`, `final String status`, `final DateTime injuredDate`, `final DateTime? recoveredDate`, `final String recoveryNote`.
  - Getters/Static: `bool get isActive`, `String get injuredDateIso`, `String get injuredDateLabel`, `static List<InjuryLog> filterByStatus(List<InjuryLog> items, String filter)`.
  - Methods: `factory InjuryLog.fromJson(Map<String, dynamic> json)`, `Map<String, dynamic> toJson()`, `InjuryLog copyWith({..., bool clearRecoveredDate = false})`.

- [ ] **Step 1: Viết bộ unit test thất bại trước tại `nhom01-65ktpm/src/test/body_injury_model_test.dart`**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/body_injury/models/body_metric_log.dart';
import 'package:src/features/body_injury/models/injury_log.dart';

void main() {
  group('BodyMetricLog', () {
    test('tính BMI và phân loại đúng chuẩn', () {
      final fit = BodyMetricLog(
        userId: 'u1',
        recordedDate: DateTime(2026, 12, 20),
        weightKg: 68.0,
        heightCm: 175.0,
        readinessScore: 5,
        sleepHours: 8.0,
      );
      expect(fit.bmi, closeTo(22.2, 0.05));
      expect(fit.bmiCategory, 'Cân đối');

      final invalid = fit.copyWith(heightCm: 0);
      expect(invalid.bmi, 0.0);
      expect(invalid.bmiCategory, 'Chưa xác định');
    });

    test('toJson và fromJson khớp cột body_metric_logs và xử lý null note', () {
      final item = BodyMetricLog(
        userId: 'u1',
        recordedDate: DateTime(2026, 12, 20),
        weightKg: 70.5,
        heightCm: 176.0,
        readinessScore: 4,
        sleepHours: 7.5,
        note: 'Cơ đùi hơi căng',
      );
      final map = item.toJson();
      expect(map.containsKey('id'), isFalse);
      expect(map['recorded_date'], '2026-12-20');
      expect(map['weight_kg'], 70.5);

      final parsed = BodyMetricLog.fromJson({...map, 'id': 3, 'note': null});
      expect(parsed.id, 3);
      expect(parsed.note, '');
      expect(parsed.dateLabel, '20/12/2026');
    });
  });

  group('InjuryLog', () {
    test('toJson/fromJson, clearRecoveredDate và filterByStatus', () {
      final active = InjuryLog(
        id: 1,
        userId: 'u1',
        title: 'Lật cổ chân phải',
        bodyPart: 'Cổ chân',
        severity: 'Trung bình',
        status: 'Đang hồi phục',
        injuredDate: DateTime(2026, 12, 18),
      );
      expect(active.isActive, isTrue);

      final recovered = active.copyWith(
        status: 'Đã hồi phục',
        recoveredDate: DateTime(2026, 12, 20),
      );
      expect(recovered.isActive, isFalse);
      expect(recovered.toJson()['recovered_date'], '2026-12-20');

      final reopened = recovered.copyWith(
        status: 'Đang hồi phục',
        clearRecoveredDate: true,
      );
      expect(reopened.recoveredDate, isNull);
      expect(reopened.toJson()['recovered_date'], isNull);

      final parsed = InjuryLog.fromJson({
        ...active.toJson(),
        'id': 2,
        'recovery_note': null,
        'recovered_date': null,
      });
      expect(parsed.recoveryNote, '');
      expect(parsed.recoveredDate, isNull);

      final list = [active, recovered];
      expect(InjuryLog.filterByStatus(list, 'Tất cả').length, 2);
      expect(InjuryLog.filterByStatus(list, 'Đang hồi phục').length, 1);
      expect(InjuryLog.filterByStatus(list, 'Đã hồi phục').length, 1);
    });
  });
}
```

- [ ] **Step 2: Chạy test để xác nhận fail (chưa có model)**

Run: `cd nhom01-65ktpm/src; flutter test test/body_injury_model_test.dart`
Expected: FAIL vì chưa tồn tại `body_metric_log.dart` và `injury_log.dart`.

- [ ] **Step 3: Cài đặt `body_metric_log.dart` và `injury_log.dart`**

Tạo hai file model với đúng signature và logic:
- `BodyMetricLog.bmi`: trả `0.0` nếu `weightKg <= 0 || heightCm <= 0`; ngược lại tính `weightKg / ((heightCm / 100) * (heightCm / 100))`.
- `BodyMetricLog.bmiCategory`: `<= 0` -> `'Chưa xác định'`, `< 18.5` -> `'Thiếu cân'`, `< 25.0` -> `'Cân đối'`, `< 30.0` -> `'Thừa cân'`, còn lại `'Béo phì'`.
- `InjuryLog.toJson()`: luôn xuất `'recovered_date': recoveredDate != null ? _isoDate(recoveredDate!) : null` để cập nhật xóa ngày hồi phục lên Supabase khi cần.

- [ ] **Step 4: Chạy test và `flutter analyze` để xác nhận pass**

Run: `cd nhom01-65ktpm/src; flutter analyze; flutter test test/body_injury_model_test.dart`
Expected: `No issues found!` và `All tests passed!`.

- [ ] **Step 5: Commit Task 2**

Run:
```powershell
git add nhom01-65ktpm/src/lib/features/body_injury/models/body_metric_log.dart nhom01-65ktpm/src/lib/features/body_injury/models/injury_log.dart nhom01-65ktpm/src/test/body_injury_model_test.dart
git commit -m "feat(nhom01-65ktpm): add BodyMetricLog and InjuryLog models with unit tests"
```

---

### Task 3: Service `BodyInjuryService` (TDD)

**Files:**
- Create: `nhom01-65ktpm/src/lib/features/body_injury/services/body_injury_service.dart`
- Test: `nhom01-65ktpm/src/test/body_injury_service_test.dart`

**Interfaces:**
- Consumes: `BodyMetricLog`, `InjuryLog` (từ Task 2).
- Produces in `body_injury_service.dart`:
  - `class BodyInjurySummary`: `final BodyMetricLog? latestMetric`, `final int activeInjuryCount`, `const BodyInjurySummary({this.latestMetric, this.activeInjuryCount = 0})`.
  - `class BodyInjuryService`:
    - `BodyInjuryService({SupabaseClient? client})`
    - `Future<List<BodyMetricLog>> listMetrics(String userId)`
    - `Future<BodyMetricLog> saveMetric(BodyMetricLog log)`
    - `Future<void> deleteMetric(int id)`
    - `Future<List<InjuryLog>> listInjuries(String userId)`
    - `Future<InjuryLog> saveInjury(InjuryLog injury)`
    - `Future<InjuryLog> markRecovered(InjuryLog injury, {DateTime? recoveredDate})`
    - `Future<void> deleteInjury(int id)`
    - `static BodyInjurySummary summarize(List<BodyMetricLog> metrics, List<InjuryLog> injuries)` (trả `BodyInjurySummary` gồm `latestMetric` và `activeInjuryCount` để tách logic tóm tắt thuần túy).

- [ ] **Step 1: Viết test thất bại trước tại `nhom01-65ktpm/src/test/body_injury_service_test.dart`**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/body_injury/models/body_metric_log.dart';
import 'package:src/features/body_injury/models/injury_log.dart';
import 'package:src/features/body_injury/services/body_injury_service.dart';

void main() {
  test('BodyInjuryService ném StateError khi Supabase chưa khởi tạo hoặc userId rỗng', () async {
    final service = BodyInjuryService();
    await expectLater(service.listMetrics(''), throwsA(isA<StateError>()));
    await expectLater(service.listInjuries('user-1'), throwsA(isA<StateError>()));
  });

  test('BodyInjuryService.summarize chọn chỉ số mới nhất và đếm chấn thương đang hồi phục', () {
    final metrics = [
      BodyMetricLog(
        id: 2,
        userId: 'u1',
        recordedDate: DateTime(2026, 12, 20),
        weightKg: 68.5,
        heightCm: 175,
        readinessScore: 5,
        sleepHours: 8,
      ),
      BodyMetricLog(
        id: 1,
        userId: 'u1',
        recordedDate: DateTime(2026, 12, 18),
        weightKg: 69.0,
        heightCm: 175,
        readinessScore: 3,
        sleepHours: 6.5,
      ),
    ];
    final injuries = [
      InjuryLog(
        id: 1,
        userId: 'u1',
        title: 'Đau cổ chân',
        bodyPart: 'Cổ chân',
        severity: 'Nhẹ',
        status: 'Đang hồi phục',
        injuredDate: DateTime(2026, 12, 19),
      ),
      InjuryLog(
        id: 2,
        userId: 'u1',
        title: 'Căng bắp chân',
        bodyPart: 'Bắp chân',
        severity: 'Nhẹ',
        status: 'Đã hồi phục',
        injuredDate: DateTime(2026, 12, 10),
        recoveredDate: DateTime(2026, 12, 15),
      ),
    ];

    final summary = BodyInjuryService.summarize(metrics, injuries);
    expect(summary.latestMetric?.weightKg, 68.5);
    expect(summary.activeInjuryCount, 1);
  });
}
```

- [ ] **Step 2: Chạy test để xác nhận fail**

Run: `cd nhom01-65ktpm/src; flutter test test/body_injury_service_test.dart`
Expected: FAIL vì chưa có `body_injury_service.dart`.

- [ ] **Step 3: Cài đặt `body_injury_service.dart`**

Cài đặt `BodyInjuryService` với pattern `Supabase.instance.isInitialized ? supabase : null` trong constructor, helper `_requireClient(String? userId)` ném `StateError` khi client chưa sẵn sàng hoặc `userId` rỗng, và CRUD đầy đủ trên `body_metric_logs` / `injury_logs` (insert khi `id == null`, update khi `id != null`, sắp xếp `recorded_date` / `injured_date` giảm dần). `markRecovered` gọi `saveInjury(injury.copyWith(status: 'Đã hồi phục', recoveredDate: recoveredDate ?? DateTime.now()))`.

- [ ] **Step 4: Chạy test và `flutter analyze`**

Run: `cd nhom01-65ktpm/src; flutter analyze; flutter test test/body_injury_service_test.dart`
Expected: `No issues found!` và `All tests passed!`.

- [ ] **Step 5: Commit Task 3**

Run:
```powershell
git add nhom01-65ktpm/src/lib/features/body_injury/services/body_injury_service.dart nhom01-65ktpm/src/test/body_injury_service_test.dart
git commit -m "feat(nhom01-65ktpm): add BodyInjuryService for Supabase CRUD and summary"
```

---

### Task 4: Giao diện Sổ tay Thể trạng & Chấn thương (Forms + Main Screen)

**Files:**
- Create: `nhom01-65ktpm/src/lib/features/body_injury/widgets/body_metric_form_sheet.dart`
- Create: `nhom01-65ktpm/src/lib/features/body_injury/widgets/injury_form_sheet.dart`
- Create: `nhom01-65ktpm/src/lib/features/body_injury/views/body_injury_screen.dart`
- Test: `nhom01-65ktpm/src/test/body_injury_screen_test.dart`

**Interfaces:**
- Consumes: `BodyMetricLog`, `InjuryLog`, `BodyInjuryService`.
- Produces:
  - `showBodyMetricFormSheet(BuildContext context, {required String userId, required BodyInjuryService service, BodyMetricLog? existing}) -> Future<bool?>`
  - `showInjuryFormSheet(BuildContext context, {required String userId, required BodyInjuryService service, InjuryLog? existing}) -> Future<bool?>`
  - `class BodyInjuryScreen extends StatefulWidget`: `const BodyInjuryScreen({super.key, this.service, this.userId = ''});`

- [ ] **Step 1: Viết widget test thất bại trước tại `nhom01-65ktpm/src/test/body_injury_screen_test.dart`**

Tạo `_FakeBodyInjuryService extends BodyInjuryService` lưu in-memory trong test để kiểm chứng không cần mạng:
1. Hiển thị thẻ tóm tắt BMI (`22.2`), số chấn thương đang hồi phục (`1`), và danh sách chỉ số cơ thể ở tab `Chỉ số cơ thể`.
2. Mở form ghi chỉ số, nhập cân nặng `10` (ngoài khoảng `25..200`), nhấn Lưu -> hiển thị lỗi validation tiếng Việt và không gọi `saveMetric`.
3. Chuyển sang tab `Chấn thương`, lọc `Đang hồi phục`, nhấn nút `Đánh dấu đã hồi phục` -> số chấn thương đang hồi phục trên thẻ tóm tắt cập nhật về `0`.
4. Khi service ném lỗi ở `listMetrics`, màn hình hiện nút `Thử lại` thay vì crash.

- [ ] **Step 2: Chạy test để xác nhận fail**

Run: `cd nhom01-65ktpm/src; flutter test test/body_injury_screen_test.dart`
Expected: FAIL vì chưa tồn tại các file UI của `body_injury`.

- [ ] **Step 3: Cài đặt `body_metric_form_sheet.dart`, `injury_form_sheet.dart` và `body_injury_screen.dart`**

- `BodyMetricFormSheet`: form nhập cân nặng (`25..200`), chiều cao (`100..230`), giờ ngủ (`0..24`), chọn điểm sẵn sàng 1–5 bằng chip, chọn ngày, ghi chú; hiển thị xem trước BMI trực tiếp khi người dùng gõ.
- `InjuryFormSheet`: form nhập tên chấn thương (bắt buộc không rỗng), chọn vùng cơ thể (`kInjuryBodyParts`), mức độ (`kInjurySeverities`), trạng thái (`kInjuryStatuses`), ngày chấn thương, ghi chú điều trị.
- `BodyInjuryScreen`: AppBar `"Thể Trạng & Chấn Thương"`, Summary Card (`BMI`, `Cân nặng`, `Sẵn sàng`, `Chấn thương đang theo dõi`), `TabBar` 2 tab (`Chỉ số cơ thể`, `Chấn thương`), FAB theo ngữ cảnh tab, hỗ trợ nút `Sửa`, `Xóa` (có confirm dialog), và `Đánh dấu đã hồi phục`. Dùng fallback `widget.userId.isNotEmpty ? widget.userId : (AuthService().currentUserId ?? '')`.

- [ ] **Step 4: Chạy test và `flutter analyze`**

Run: `cd nhom01-65ktpm/src; flutter analyze; flutter test test/body_injury_screen_test.dart`
Expected: `No issues found!` và `All tests passed!`.

- [ ] **Step 5: Commit Task 4**

Run:
```powershell
git add nhom01-65ktpm/src/lib/features/body_injury/widgets/body_metric_form_sheet.dart nhom01-65ktpm/src/lib/features/body_injury/widgets/injury_form_sheet.dart nhom01-65ktpm/src/lib/features/body_injury/views/body_injury_screen.dart nhom01-65ktpm/src/test/body_injury_screen_test.dart
git commit -m "feat(nhom01-65ktpm): add BodyInjuryScreen and form sheets with widget tests"
```

---

### Task 5: Gắn lối vào an toàn vào Hồ sơ Cầu thủ (`ExtensionHubSection`)

**Files:**
- Create: `nhom01-65ktpm/src/lib/features/extensions/extension_hub_section.dart`
- Modify: `nhom01-65ktpm/src/lib/screens/profile_screen.dart:1-10,750-758` (chỉ thêm đúng 2 dòng)
- Test: `nhom01-65ktpm/src/test/extension_hub_test.dart`

**Interfaces:**
- Consumes: `BodyInjuryScreen` (từ Task 4).
- Produces: `class ExtensionHubSection extends StatelessWidget` (hiển thị card điều hướng mở `BodyInjuryScreen`).

- [ ] **Step 1: Viết widget test thất bại trước tại `nhom01-65ktpm/src/test/extension_hub_test.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/extensions/extension_hub_section.dart';

void main() {
  testWidgets('ExtensionHubSection hiển thị lối tắt Sổ tay Thể trạng & Chấn thương', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: ExtensionHubSection()),
        ),
      ),
    );

    expect(find.text('Sổ Tay Thể Trạng & Chấn Thương'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Chạy test để xác nhận fail**

Run: `cd nhom01-65ktpm/src; flutter test test/extension_hub_test.dart`
Expected: FAIL vì chưa có `extension_hub_section.dart`.

- [ ] **Step 3: Tạo `extension_hub_section.dart` và chèn đúng 2 dòng vào `profile_screen.dart`**

- Trong `extension_hub_section.dart`: dựng card theo đúng style card `ReminderScreen` trong `profile_screen.dart` để mở `BodyInjuryScreen()`.
- Trong `nhom01-65ktpm/src/lib/screens/profile_screen.dart`:
  - Thêm `import '../features/extensions/extension_hub_section.dart';` ở đầu file.
  - Thêm `const ExtensionHubSection(),` ngay sau `const SizedBox(height: 14),` (dòng 755, ngay trên nút `ĐỔI MẬT KHẨU TÀI KHOẢN`).

- [ ] **Step 4: Chạy toàn bộ test suite hiện có + mới và `flutter analyze`**

Run: `cd nhom01-65ktpm/src; flutter analyze; flutter test`
Expected: `No issues found!` và toàn bộ test (bao gồm `main_navigation_test.dart` và các test mới) pass 100%.

- [ ] **Step 5: Commit Task 5**

Run:
```powershell
git add nhom01-65ktpm/src/lib/features/extensions/extension_hub_section.dart nhom01-65ktpm/src/lib/screens/profile_screen.dart nhom01-65ktpm/src/test/extension_hub_test.dart
git commit -m "feat(nhom01-65ktpm): hook BodyInjuryScreen into Profile via ExtensionHubSection"
```
