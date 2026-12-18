import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/models/match_journal.dart';
import 'package:src/screens/match_journal_form_screen.dart';
import 'package:src/services/match_journal_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

SupabaseClient _fakeClient() => SupabaseClient(
      'http://localhost',
      'test-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );

/// Giả lập bảng match_journals: [hasV2] = false nghĩa là chưa chạy migration.
class FakeTableService extends MatchJournalService {
  FakeTableService({required this.hasV2}) : super(client: _fakeClient());

  final bool hasV2;
  final writes = <Map<String, dynamic>>[];

  @override
  Future<Map<String, dynamic>> writeRow(Map<String, dynamic> json, int? id) async {
    writes.add(json);
    if (!hasV2 && json.keys.any(MatchJournal.v2Columns.contains)) {
      throw const PostgrestException(
        message: "Could not find the 'opponent' column of 'match_journals' in the schema cache",
        code: 'PGRST204',
      );
    }
    return {...json, 'id': id ?? 1};
  }
}

MatchJournal _journal() => MatchJournal(
      userId: 'u',
      date: DateTime(2026, 12, 18),
      rating: 4,
      goals: 1,
      opponent: 'FC Bách Khoa',
      scoreFor: 2,
      scoreAgainst: 1,
      tags: const ['Mất bóng'],
    );

void main() {
  setUp(() => MatchJournalService.v2Missing = null);

  test('CSDL chưa nâng cấp: vẫn lưu được với cột cũ', () async {
    final service = FakeTableService(hasV2: false);
    final saved = await service.save(_journal());

    expect(service.writes.length, 2); // thử đủ cột, lỗi, lưu lại kiểu cũ
    expect(service.writes.last.keys.any(MatchJournal.v2Columns.contains), isFalse);
    expect(service.writes.last['goals'], 1);
    expect(service.writes.last['rating'], 4);
    expect(saved.id, 1);
    expect(service.lastSaveWasLegacy, isTrue);
    expect(MatchJournalService.v2Missing, isTrue);
  });

  test('Đã biết CSDL thiếu cột thì lưu thẳng kiểu cũ, không thử lại', () async {
    MatchJournalService.v2Missing = true;
    final service = FakeTableService(hasV2: false);
    await service.save(_journal());

    expect(service.writes.length, 1);
    expect(service.lastSaveWasLegacy, isTrue);
  });

  test('CSDL đã nâng cấp: lưu đủ cột mới', () async {
    final service = FakeTableService(hasV2: true);
    final saved = await service.save(_journal());

    expect(service.writes.length, 1);
    expect(service.writes.single['opponent'], 'FC Bách Khoa');
    expect(saved.result, 'Thắng');
    expect(service.lastSaveWasLegacy, isFalse);
    expect(MatchJournalService.v2Missing, isFalse);
  });

  test('Lỗi khác không bị nuốt', () async {
    final service = _AlwaysFail();
    expect(() => service.save(_journal()), throwsA(isA<PostgrestException>()));
  });

  test('Nhận diện lỗi thiếu cột từ PostgREST và Postgres', () {
    expect(
      MatchJournalService.isMissingV2Column(const PostgrestException(
        message: "Could not find the 'tags' column of 'match_journals' in the schema cache",
        code: 'PGRST204',
      )),
      isTrue,
    );
    expect(
      MatchJournalService.isMissingV2Column(const PostgrestException(
        message: 'column "score_for" of relation "match_journals" does not exist',
        code: '42703',
      )),
      isTrue,
    );
    expect(
      MatchJournalService.isMissingV2Column(const PostgrestException(
        message: 'new row violates row-level security policy',
        code: '42501',
      )),
      isFalse,
    );
  });

  test('Đoán trạng thái CSDL từ dữ liệu tải về', () {
    expect(MatchJournalService.detectV2Missing([]), isNull);
    expect(MatchJournalService.detectV2Missing([{'id': 1, 'goals': 0}]), isTrue);
    expect(MatchJournalService.detectV2Missing([{'id': 1, 'opponent': null}]), isFalse);
  });

  testWidgets('Form hiện dòng nhắc khi CSDL chưa nâng cấp', (tester) async {
    MatchJournalService.v2Missing = true;
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: MatchJournalForm(
          existing: null,
          service: FakeTableService(hasV2: false),
          userId: 'u',
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text(LegacySchemaNotice.message), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _AlwaysFail extends MatchJournalService {
  _AlwaysFail() : super(client: _fakeClient());

  @override
  Future<Map<String, dynamic>> writeRow(Map<String, dynamic> json, int? id) async =>
      throw const PostgrestException(message: 'permission denied', code: '42501');
}
