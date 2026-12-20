import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/tactical_board/models/tactical_board.dart';
import 'package:src/features/tactical_board/models/tactical_presets.dart';
import 'package:src/features/tactical_board/services/tactical_board_service.dart';
import 'package:src/features/tactical_board/views/tactical_board_editor_screen.dart';
import 'package:src/features/tactical_board/views/tactical_board_list_screen.dart';

class _FakeTacticalBoardService extends TacticalBoardService {
  final List<TacticalBoard> boards;
  int saveCalls = 0;
  bool failOnSave = false;

  _FakeTacticalBoardService({List<TacticalBoard>? boards})
      : boards = List.of(boards ?? []);

  @override
  Future<List<TacticalBoard>> listMine(String userId) async => List.of(boards);

  @override
  Future<TacticalBoard> save(TacticalBoard board) async {
    saveCalls++;
    if (failOnSave) {
      throw StateError('Lỗi lưu Supabase');
    }
    if (board.id == null) {
      final created = board.copyWith(id: boards.length + 100);
      boards.insert(0, created);
      return created;
    }
    final idx = boards.indexWhere((b) => b.id == board.id);
    if (idx >= 0) boards[idx] = board;
    return board;
  }

  @override
  Future<void> delete(int id) async {
    boards.removeWhere((b) => b.id == id);
  }
}

class _FailingListTacticalBoardService extends TacticalBoardService {
  @override
  Future<List<TacticalBoard>> listMine(String userId) async {
    throw StateError('Mất kết nối');
  }
}

void main() {
  _FakeTacticalBoardService createSeeded() {
    return _FakeTacticalBoardService(
      boards: [
        TacticalBoard(
          id: 1,
          userId: 'u1',
          title: 'Đội hình 7v7 ép sân',
          matchFormat: '7v7',
          formation: '2-3-1',
          playerRole: 'Tiền đạo',
          markers: TacticalPresets.buildFormationMarkers('7v7', '2-3-1'),
          notes: 'Gây áp lực tuyến trên',
        ),
        TacticalBoard(
          id: 2,
          userId: 'u1',
          title: 'Sân 5 phản công nhanh',
          matchFormat: '5v5',
          formation: '1-2-1',
          playerRole: 'Tiền vệ',
          markers: TacticalPresets.buildFormationMarkers('5v5', '1-2-1'),
          notes: 'Chuyển trạng thái nhanh',
        ),
      ],
    );
  }

  testWidgets('TacticalBoardListScreen hiển thị, lọc format và tìm kiếm sơ đồ',
      (tester) async {
    final service = createSeeded();

    await tester.pumpWidget(
      MaterialApp(
        home: TacticalBoardListScreen(service: service, userId: 'u1'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Đội hình 7v7 ép sân'), findsOneWidget);
    expect(find.text('Sân 5 phản công nhanh'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, '5v5'));
    await tester.pumpAndSettle();
    expect(find.text('Sân 5 phản công nhanh'), findsOneWidget);
    expect(find.text('Đội hình 7v7 ép sân'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Tất cả'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('tactical_search_field')),
      'ep san',
    );
    await tester.pumpAndSettle();
    expect(find.text('Đội hình 7v7 ép sân'), findsOneWidget);
    expect(find.text('Sân 5 phản công nhanh'), findsNothing);
  });

  testWidgets(
      'TacticalBoardEditorScreen chặn tên rỗng, giới hạn tối đa 5 đối thủ và lưu thành công',
      (tester) async {
    final service = createSeeded();

    await tester.pumpWidget(
      MaterialApp(
        home: TacticalBoardListScreen(service: service, userId: 'u1'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tạo sơ đồ mới'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('tactical_save_button')));
    await tester.tap(find.byKey(const Key('tactical_save_button')));
    await tester.pumpAndSettle();
    expect(find.text('Vui lòng nhập tên sơ đồ chiến thuật'), findsOneWidget);
    expect(service.saveCalls, 0);

    for (int i = 0; i < 6; i++) {
      await tester.ensureVisible(find.byKey(const Key('add_opponent_button')));
      await tester.tap(find.byKey(const Key('add_opponent_button')));
      await tester.pumpAndSettle();
    }
    expect(find.text('Tối đa 5 cầu thủ đối thủ'), findsOneWidget);
    expect(find.text('Đ5'), findsOneWidget);
    expect(find.text('Đ6'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('tactical_title_field')));
    await tester.enterText(
      find.byKey(const Key('tactical_title_field')),
      'Sơ đồ chiến thuật mới',
    );
    await tester.ensureVisible(find.byKey(const Key('tactical_save_button')));
    await tester.tap(find.byKey(const Key('tactical_save_button')));
    await tester.pumpAndSettle();

    expect(service.saveCalls, 1);
    expect(find.text('Sơ đồ chiến thuật mới'), findsOneWidget);
  });

  testWidgets(
      'TacticalBoardEditorScreen giữ nguyên màn hình khi lưu lỗi và List hiển thị Thử lại khi lỗi',
      (tester) async {
    final failingService = _FakeTacticalBoardService()..failOnSave = true;

    await tester.pumpWidget(
      MaterialApp(
        home: TacticalBoardEditorScreen(
          userId: 'u1',
          service: failingService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('tactical_title_field')),
      'Sơ đồ thử lỗi',
    );
    await tester.ensureVisible(find.byKey(const Key('tactical_save_button')));
    await tester.tap(find.byKey(const Key('tactical_save_button')));
    await tester.pumpAndSettle();

    expect(find.byType(TacticalBoardEditorScreen), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: TacticalBoardListScreen(
          service: _FailingListTacticalBoardService(),
          userId: 'u1',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Thử lại'), findsOneWidget);
  });
}
