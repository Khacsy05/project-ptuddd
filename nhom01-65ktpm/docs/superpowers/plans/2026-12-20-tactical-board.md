# Bảng Chiến Thuật & Sơ Đồ Đội Hình (Tactical Board) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Thêm phân hệ Bảng Chiến Thuật 2D (`Tactical Board`) hỗ trợ sơ đồ sân 5/7/11, kéo thả vị trí cầu thủ trên sân cỏ vẽ bằng `CustomPainter`, đánh dấu vị trí bản thân, thêm/xóa đối thủ, ghi chú chiến thuật và lưu trữ Supabase mà không đụng mã nguồn của các thành viên khác.

**Architecture:** Toàn bộ mã nguồn mới nằm gọn trong `nhom01-65ktpm/src/lib/features/tactical_board/` (`models/`, `services/`, `widgets/`, `views/`) kèm script SQL độc lập `nhom01-65ktpm/Database/tactical_board_schema.sql`. Lối vào UI được gắn thêm ngay trong `ExtensionHubSection` (`nhom01-65ktpm/src/lib/features/extensions/extension_hub_section.dart`) đã tạo ở kế hoạch 1, nên không chỉnh sửa bất kỳ file nào thuộc 5 thành viên khác.

**Tech Stack:** Flutter (`CustomPainter`, `GestureDetector`, `LayoutBuilder`), Supabase PostgreSQL (`JSONB` + RLS), `flutter_test`.

**Spec:** `nhom01-65ktpm/docs/superpowers/specs/2026-12-20-tactical-board-design.md`

## Global Constraints
- Không thêm hoặc chỉnh sửa bất kỳ dependency nào trong `nhom01-65ktpm/src/pubspec.yaml`.
- Không sửa `nhom01-65ktpm/Database/supabase_schema.sql` hay bất kỳ screen/model/service nào của 5 thành viên khác (kể cả `profile_screen.dart` đã hook xong ở kế hoạch 1).
- 100% file mới/sửa đổi phải nằm trong `nhom01-65ktpm/`; mọi lệnh `git add` chỉ định rõ từng file trong `nhom01-65ktpm/` (không dùng `git add .` ở root).
- Tạo nhánh riêng `feature/nhom01-65ktpm/tactical-board` (tách từ `feature/nhom01-65ktpm/body-injury-log` nếu chưa merge, hoặc từ `nhom01-65ktpm` sau khi đã merge kế hoạch 1).
- Mỗi task đều phải vượt qua `flutter analyze` và `flutter test`, sau đó `git commit` theo cú pháp `feat(nhom01-65ktpm): ...`.

## Review Focus
- Kéo marker ra sát mép hoặc vượt ngoài khung sân -> `TacticalMarker.clamped` phải kẹp `x, y` trong `[0.06, 0.94]` để marker không biến mất khỏi sân (pin ở Task 2 & Task 4).
- Dữ liệu `markers` từ Supabase trả về `null`, chuỗi JSON hoặc tổ hợp `format/formation` không khớp -> `TacticalBoard.fromJson` và `TacticalPresets.buildFormationMarkers` phải fallback an toàn, không ném exception (pin ở Task 2).
- Khi chạm chọn một marker đồng đội làm vị trí của bản thân (`setMyMarker`) -> chỉ duy nhất marker đó có `isMe = true`, các marker khác tự về `isMe = false`, và không cho phép chọn marker đối thủ làm `"Tôi"` (pin ở Task 2 & Task 4).
- Thêm marker đối thủ vượt ngưỡng tối đa `5` -> chặn thêm mới và thông báo rõ trên UI (pin ở Task 5).
- Lưu `TacticalBoardEditorScreen` khi tên sơ đồ trống hoặc Supabase lỗi -> chặn lưu với thông báo tiếng Việt nếu tên rỗng, và giữ nguyên dữ liệu đang chỉnh sửa khi lưu cloud lỗi (pin ở Task 5).

---

### Task 1: Tạo nhánh mới & Script SQL Supabase (`tactical_board_schema.sql`)

**Files:**
- Create: `nhom01-65ktpm/Database/tactical_board_schema.sql`

**Interfaces:**
- Produces SQL table: `public.tactical_boards` (cột: `id`, `user_id`, `title`, `match_format`, `formation`, `player_role`, `markers` JSONB, `notes`, `created_at`, `updated_at` + RLS theo `auth.uid() = user_id`).

- [ ] **Step 1: Tạo nhánh tính năng `feature/nhom01-65ktpm/tactical-board`**

Run:
```powershell
git checkout -b feature/nhom01-65ktpm/tactical-board
```
Expected: Đứng trên nhánh `feature/nhom01-65ktpm/tactical-board` kế thừa `ExtensionHubSection` từ kế hoạch 1.

- [ ] **Step 2: Viết file `nhom01-65ktpm/Database/tactical_board_schema.sql`**

Định nghĩa bảng `public.tactical_boards` với `CHECK (match_format IN ('5v5', '7v7', '11v11'))`, `markers JSONB NOT NULL DEFAULT '[]'::jsonb`, `ENABLE ROW LEVEL SECURITY`, và policy `FOR ALL TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id)`.

- [ ] **Step 3: Kiểm tra trạng thái Git và commit**

Run:
```powershell
git status
git add nhom01-65ktpm/Database/tactical_board_schema.sql nhom01-65ktpm/docs/superpowers/specs/2026-12-20-tactical-board-design.md nhom01-65ktpm/docs/superpowers/plans/2026-12-20-tactical-board.md
git commit -m "feat(nhom01-65ktpm): add Supabase schema and plan docs for tactical board"
```
Expected: Chỉ commit file `tactical_board_schema.sql`. *(Người dùng chạy SQL này trong Supabase SQL Editor trước khi test thật trên thiết bị.)*

---

### Task 2: Models & Presets Đội Hình (`TacticalMarker`, `TacticalBoard`, `TacticalPresets`) (TDD)

**Files:**
- Create: `nhom01-65ktpm/src/lib/features/tactical_board/models/tactical_marker.dart`
- Create: `nhom01-65ktpm/src/lib/features/tactical_board/models/tactical_presets.dart`
- Create: `nhom01-65ktpm/src/lib/features/tactical_board/models/tactical_board.dart`
- Test: `nhom01-65ktpm/src/test/tactical_board_model_test.dart`

**Interfaces:**
- Produces in `tactical_marker.dart`:
  - `class TacticalMarker`: `final String id`, `final String label`, `final double x`, `final double y`, `final bool isMe`, `final bool isOpponent`.
  - Methods: `TacticalMarker clamped()` (kẹp `x, y` vào `[0.06, 0.94]`), `factory TacticalMarker.fromJson(Map<String, dynamic> json)`, `Map<String, dynamic> toJson()`, `TacticalMarker copyWith(...)`.
- Produces in `tactical_presets.dart`:
  - `class TacticalPresets`:
    - `static const List<String> formats = ['5v5', '7v7', '11v11']`
    - `static List<String> formationsFor(String format)`
    - `static List<TacticalMarker> buildFormationMarkers(String format, String formation, {String myRoleLabel = 'Tôi'})`
    - `static List<TacticalMarker> selectMyMarker(List<TacticalMarker> markers, String markerId)`
- Produces in `tactical_board.dart`:
  - `class TacticalBoard`: `final int? id`, `final String userId`, `final String title`, `final String matchFormat`, `final String formation`, `final String playerRole`, `final List<TacticalMarker> markers`, `final String notes`, `final DateTime? updatedAt`.
  - Methods: `factory TacticalBoard.fromJson(Map<String, dynamic> json)`, `Map<String, dynamic> toJson()`, `TacticalBoard copyWith(...)`, `static List<TacticalBoard> filterBoards(List<TacticalBoard> items, {String format = 'Tất cả', String query = ''})`.

- [ ] **Step 1: Viết bộ unit test thất bại trước tại `nhom01-65ktpm/src/test/tactical_board_model_test.dart`**

```dart
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/tactical_board/models/tactical_board.dart';
import 'package:src/features/tactical_board/models/tactical_marker.dart';
import 'package:src/features/tactical_board/models/tactical_presets.dart';

void main() {
  test('TacticalMarker.clamped kẹp tọa độ trong [0.06, 0.94]', () {
    const out = TacticalMarker(id: 'm1', label: 'ST', x: -0.5, y: 1.4, isMe: true);
    final clamped = out.clamped();
    expect(clamped.x, 0.06);
    expect(clamped.y, 0.94);
  });

  test('TacticalPresets sinh đúng quân số cho 5v5, 7v7, 11v11 và đổi isMe duy nhất', () {
    expect(TacticalPresets.buildFormationMarkers('5v5', '1-2-1').length, 5);
    expect(TacticalPresets.buildFormationMarkers('7v7', '2-3-1').length, 7);
    expect(TacticalPresets.buildFormationMarkers('11v11', '4-3-3').length, 11);
    // Fallback an toàn khi truyền sơ đồ lạ
    expect(TacticalPresets.buildFormationMarkers('7v7', 'unknown').length, 7);

    final base = [
      const TacticalMarker(id: '1', label: 'GK', x: 0.5, y: 0.9),
      const TacticalMarker(id: '2', label: 'ST', x: 0.5, y: 0.2, isMe: true),
      const TacticalMarker(id: 'opp', label: 'Địch', x: 0.5, y: 0.4, isOpponent: true),
    ];
    final selected = TacticalPresets.selectMyMarker(base, '1');
    expect(selected.where((m) => m.isMe).map((m) => m.id).toList(), ['1']);
    // Không cho chọn marker đối thủ làm Tôi
    final ignoreOpp = TacticalPresets.selectMyMarker(selected, 'opp');
    expect(ignoreOpp.where((m) => m.isMe).map((m) => m.id).toList(), ['1']);
  });

  test('TacticalBoard parse markers từ List hoặc JSON string và lọc theo format/query', () {
    final board = TacticalBoard(
      userId: 'u1',
      title: 'Đội hình ép sân cánh trái',
      matchFormat: '7v7',
      formation: '2-3-1',
      playerRole: 'Tiền đạo',
      markers: TacticalPresets.buildFormationMarkers('7v7', '2-3-1'),
      notes: 'Chồng biên nhanh',
    );
    final json = board.toJson();
    expect(json.containsKey('id'), isFalse);

    final fromString = TacticalBoard.fromJson({
      ...json,
      'id': 12,
      'markers': jsonEncode(json['markers']),
    });
    expect(fromString.id, 12);
    expect(fromString.markers.length, 7);

    final fromNull = TacticalBoard.fromJson({...json, 'id': 13, 'markers': null});
    expect(fromNull.markers, isEmpty);

    final filtered = TacticalBoard.filterBoards([fromString], format: '7v7', query: 'ep san');
    expect(filtered.length, 1);
  });
}
```

- [ ] **Step 2: Chạy test để xác nhận fail**

Run: `cd nhom01-65ktpm/src; flutter test test/tactical_board_model_test.dart`
Expected: FAIL vì chưa tồn tại các model của `tactical_board`.

- [ ] **Step 3: Cài đặt `tactical_marker.dart`, `tactical_presets.dart`, `tactical_board.dart`**

Cài đặt đầy đủ tọa độ chuẩn hóa cho 9 sơ đồ mẫu (`1-2-1`, `2-2`, `1-1-2`, `2-3-1`, `3-2-1`, `2-2-2`, `4-3-3`, `4-4-2`, `3-5-2`), bỏ dấu tiếng Việt khi tìm kiếm trong `filterBoards`, và parse an toàn `markers` dù nhận `List` hay `String` hay `null`.

- [ ] **Step 4: Chạy test và `flutter analyze`**

Run: `cd nhom01-65ktpm/src; flutter analyze; flutter test test/tactical_board_model_test.dart`
Expected: `No issues found!` và `All tests passed!`.

- [ ] **Step 5: Commit Task 2**

Run:
```powershell
git add nhom01-65ktpm/src/lib/features/tactical_board/models/tactical_marker.dart nhom01-65ktpm/src/lib/features/tactical_board/models/tactical_presets.dart nhom01-65ktpm/src/lib/features/tactical_board/models/tactical_board.dart nhom01-65ktpm/src/test/tactical_board_model_test.dart
git commit -m "feat(nhom01-65ktpm): add TacticalBoard models and formation presets"
```

---

### Task 3: Service `TacticalBoardService` (TDD)

**Files:**
- Create: `nhom01-65ktpm/src/lib/features/tactical_board/services/tactical_board_service.dart`
- Test: `nhom01-65ktpm/src/test/tactical_board_service_test.dart`

**Interfaces:**
- Consumes: `TacticalBoard` (từ Task 2).
- Produces in `tactical_board_service.dart`:
  - `class TacticalBoardService`:
    - `TacticalBoardService({SupabaseClient? client})`
    - `Future<List<TacticalBoard>> listMine(String userId)`
    - `Future<TacticalBoard> save(TacticalBoard board)`
    - `Future<void> delete(int id)`

- [ ] **Step 1: Viết unit test thất bại trước tại `nhom01-65ktpm/src/test/tactical_board_service_test.dart`**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/tactical_board/models/tactical_board.dart';
import 'package:src/features/tactical_board/services/tactical_board_service.dart';

void main() {
  test('TacticalBoardService ném StateError khi chưa khởi tạo Supabase hoặc userId rỗng', () async {
    final service = TacticalBoardService();
    await expectLater(service.listMine(''), throwsA(isA<StateError>()));
    await expectLater(
      service.save(const TacticalBoard(
        userId: 'u1',
        title: 'Test',
        matchFormat: '7v7',
        formation: '2-3-1',
        playerRole: 'Tiền đạo',
      )),
      throwsA(isA<StateError>()),
    );
  });
}
```

- [ ] **Step 2: Chạy test để xác nhận fail**

Run: `cd nhom01-65ktpm/src; flutter test test/tactical_board_service_test.dart`
Expected: FAIL vì chưa có `tactical_board_service.dart`.

- [ ] **Step 3: Cài đặt `tactical_board_service.dart`**

CRUD trên bảng `tactical_boards` (order theo `updated_at` giảm dần, `insert` khi `id == null`, `update` khi `id != null`, cập nhật `updated_at`), bảo vệ bằng `_requireClient`.

- [ ] **Step 4: Chạy test và `flutter analyze`**

Run: `cd nhom01-65ktpm/src; flutter analyze; flutter test test/tactical_board_service_test.dart`
Expected: `No issues found!` và `All tests passed!`.

- [ ] **Step 5: Commit Task 3**

Run:
```powershell
git add nhom01-65ktpm/src/lib/features/tactical_board/services/tactical_board_service.dart nhom01-65ktpm/src/test/tactical_board_service_test.dart
git commit -m "feat(nhom01-65ktpm): add TacticalBoardService for Supabase persistence"
```

---

### Task 4: Bảng Vẽ Sân Cỏ 2D (`PitchPainter` & `InteractivePitchBoard`) (TDD)

**Files:**
- Create: `nhom01-65ktpm/src/lib/features/tactical_board/widgets/pitch_painter.dart`
- Create: `nhom01-65ktpm/src/lib/features/tactical_board/widgets/interactive_pitch_board.dart`
- Test: `nhom01-65ktpm/src/test/interactive_pitch_board_test.dart`

**Interfaces:**
- Consumes: `TacticalMarker` (từ Task 2).
- Produces:
  - `class PitchPainter extends CustomPainter`
  - `class InteractivePitchBoard extends StatelessWidget`:
    - `const InteractivePitchBoard({super.key, required this.markers, this.readOnly = false, this.onMarkerTap, this.onMarkerMoved});`

- [ ] **Step 1: Viết widget test thất bại trước tại `nhom01-65ktpm/src/test/interactive_pitch_board_test.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/tactical_board/models/tactical_marker.dart';
import 'package:src/features/tactical_board/widgets/interactive_pitch_board.dart';

void main() {
  testWidgets('InteractivePitchBoard chạm marker kích hoạt chọn và kéo cập nhật tọa độ kẹp biên', (tester) async {
    String? tappedId;
    TacticalMarker? movedMarker;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 400,
            child: InteractivePitchBoard(
              markers: const [
                TacticalMarker(id: 'm1', label: 'ST', x: 0.5, y: 0.5, isMe: true),
              ],
              onMarkerTap: (m) => tappedId = m.id,
              onMarkerMoved: (m) => movedMarker = m,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('ST'));
    await tester.pump();
    expect(tappedId, 'm1');

    await tester.drag(find.text('ST'), const Offset(500, -500));
    await tester.pump();
    expect(movedMarker, isNotNull);
    expect(movedMarker!.x, inInclusiveRange(0.06, 0.94));
    expect(movedMarker!.y, inInclusiveRange(0.06, 0.94));
  });
}
```

- [ ] **Step 2: Chạy test để xác nhận fail**

Run: `cd nhom01-65ktpm/src; flutter test test/interactive_pitch_board_test.dart`
Expected: FAIL vì chưa có `pitch_painter.dart` và `interactive_pitch_board.dart`.

- [ ] **Step 3: Cài đặt `pitch_painter.dart` và `interactive_pitch_board.dart`**

- `PitchPainter`: vẽ nền cỏ sọc tối xanh lục đậm (`#0D2818` / `#10321E`), đường biên trắng mờ, vòng tròn giữa sân, khu vực vòng cấm 2 đầu sân và chấm phạt đền.
- `InteractivePitchBoard`: dùng `LayoutBuilder` định vị từng marker tại `(marker.x * constraints.maxWidth, marker.y * constraints.maxHeight)`; màu `#F59E0B` cho marker `isMe`, `#10B981` cho đồng đội, `#EF4444` cho đối thủ (`isOpponent`); khi `readOnly == false`, kéo `onPanUpdate` cộng delta chuẩn hóa và gọi `.clamped()` trước khi trả về `onMarkerMoved`.

- [ ] **Step 4: Chạy test và `flutter analyze`**

Run: `cd nhom01-65ktpm/src; flutter analyze; flutter test test/interactive_pitch_board_test.dart`
Expected: `No issues found!` và `All tests passed!`.

- [ ] **Step 5: Commit Task 4**

Run:
```powershell
git add nhom01-65ktpm/src/lib/features/tactical_board/widgets/pitch_painter.dart nhom01-65ktpm/src/lib/features/tactical_board/widgets/interactive_pitch_board.dart nhom01-65ktpm/src/test/interactive_pitch_board_test.dart
git commit -m "feat(nhom01-65ktpm): add 2D PitchPainter and draggable InteractivePitchBoard"
```

---

### Task 5: Màn hình Danh sách, Trình chỉnh sửa Chiến thuật & Cập nhật `ExtensionHubSection`

**Files:**
- Create: `nhom01-65ktpm/src/lib/features/tactical_board/views/tactical_board_editor_screen.dart`
- Create: `nhom01-65ktpm/src/lib/features/tactical_board/views/tactical_board_list_screen.dart`
- Modify: `nhom01-65ktpm/src/lib/features/extensions/extension_hub_section.dart` (thêm card `"Bảng Chiến Thuật 2D"`)
- Test: `nhom01-65ktpm/src/test/tactical_board_screens_test.dart`
- Modify Test: `nhom01-65ktpm/src/test/extension_hub_test.dart`

**Interfaces:**
- Consumes: `TacticalBoard`, `TacticalMarker`, `TacticalPresets`, `TacticalBoardService`, `InteractivePitchBoard`.
- Produces:
  - `class TacticalBoardListScreen extends StatefulWidget`: `const TacticalBoardListScreen({super.key, this.service, this.userId = ''});`
  - `class TacticalBoardEditorScreen extends StatefulWidget`: `const TacticalBoardEditorScreen({super.key, required this.userId, required this.service, this.existing});`

- [ ] **Step 1: Viết widget test thất bại trước tại `tactical_board_screens_test.dart` và cập nhật `extension_hub_test.dart`**

Trong `tactical_board_screens_test.dart` (dùng `_FakeTacticalBoardService`):
1. `TacticalBoardListScreen` hiển thị danh sách sơ đồ, lọc theo `5v5` / `7v7` / `11v11` và tìm kiếm theo từ khóa.
2. Mở `TacticalBoardEditorScreen`, để tên sơ đồ rỗng rồi nhấn `Lưu` -> chặn lưu và hiển thị lỗi validate.
3. Nhập tên hợp lệ, thêm tối đa 5 đối thủ -> lần nhấn thứ 6 không vượt quá 5 đối thủ và hiện cảnh báo.
4. Lưu thành công -> cập nhật vào danh sách trên `TacticalBoardListScreen`.
5. Trong `extension_hub_test.dart`: kiểm tra cả hai thẻ `"Sổ Tay Thể Trạng & Chấn Thương"` và `"Bảng Chiến Thuật 2D"` đều hiển thị.

- [ ] **Step 2: Chạy test để xác nhận fail**

Run: `cd nhom01-65ktpm/src; flutter test test/tactical_board_screens_test.dart test/extension_hub_test.dart`
Expected: FAIL vì chưa có màn hình danh sách/chỉnh sửa và thẻ thứ hai trong hub.

- [ ] **Step 3: Cài đặt `tactical_board_editor_screen.dart`, `tactical_board_list_screen.dart` và cập nhật `extension_hub_section.dart`**

- `TacticalBoardEditorScreen`: chọn thể thức (`5v5`, `7v7`, `11v11`), chọn sơ đồ mẫu từ `TacticalPresets`, nút `Thêm đối thủ` (tối đa 5 marker `isOpponent`) và `Xóa đối thủ`, chạm vào marker đồng đội để gắn `Tôi` (`selectMyMarker`), kéo thả marker trực tiếp trên `InteractivePitchBoard`, ghi chú chiến thuật, validate tên không rỗng trước khi `service.save(...)`.
- `TacticalBoardListScreen`: thanh tìm kiếm, filter chips (`Tất cả`, `5v5`, `7v7`, `11v11`), card hiển thị bản thu nhỏ `InteractivePitchBoard(readOnly: true)` kèm ghi chú, nút mở chỉnh sửa/xóa, FAB `+ Tạo sơ đồ mới`.
- `ExtensionHubSection`: thêm thẻ `"Bảng Chiến Thuật 2D"` mở `TacticalBoardListScreen()`.

- [ ] **Step 4: Chạy toàn bộ `flutter analyze` và `flutter test`**

Run: `cd nhom01-65ktpm/src; flutter analyze; flutter test`
Expected: `No issues found!` và 100% test toàn dự án pass.

- [ ] **Step 5: Commit Task 5**

Run:
```powershell
git add nhom01-65ktpm/src/lib/features/tactical_board/views/tactical_board_editor_screen.dart nhom01-65ktpm/src/lib/features/tactical_board/views/tactical_board_list_screen.dart nhom01-65ktpm/src/lib/features/extensions/extension_hub_section.dart nhom01-65ktpm/src/test/tactical_board_screens_test.dart nhom01-65ktpm/src/test/extension_hub_test.dart
git commit -m "feat(nhom01-65ktpm): add TacticalBoard screens and wire into ExtensionHubSection"
```
