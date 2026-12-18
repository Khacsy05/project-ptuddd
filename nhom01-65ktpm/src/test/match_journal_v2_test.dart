import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/models/match_insights.dart';
import 'package:src/models/match_journal.dart';
import 'package:src/screens/match_head_to_head_sheet.dart';
import 'package:src/screens/match_journal_form_screen.dart';
import 'package:src/screens/match_share_sheet.dart';
import 'package:src/services/match_journal_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

MatchJournal m({
  int? id,
  required DateTime date,
  String type = 'Trận đấu',
  int rating = 3,
  int goals = 0,
  int assists = 0,
  String? opponent,
  int? scoreFor,
  int? scoreAgainst,
  List<String> tags = const [],
  int? minutes,
  bool? isHome,
}) =>
    MatchJournal(
      id: id,
      userId: 'u',
      date: date,
      matchType: type,
      rating: rating,
      goals: goals,
      assists: assists,
      opponent: opponent,
      scoreFor: scoreFor,
      scoreAgainst: scoreAgainst,
      tags: tags,
      minutesPlayed: minutes,
      isHome: isHome,
    );

void main() {
  group('Model v2', () {
    test('toJson/fromJson giữ đủ cột mở rộng', () {
      final j = MatchJournal(
        userId: 'u',
        date: DateTime(2026, 12, 1),
        rating: 4,
        goals: 1,
        opponent: '  FC Bách Khoa ',
        scoreFor: 3,
        scoreAgainst: 1,
        minutesPlayed: 75,
        position: 'Tiền vệ',
        isHome: false,
        tags: const ['Pressing tốt', 'Mất bóng'],
      );
      final map = j.toJson();
      expect(map['opponent'], 'FC Bách Khoa');
      expect(map['score_for'], 3);
      expect(map['score_against'], 1);
      expect(map['minutes_played'], 75);
      expect(map['position'], 'Tiền vệ');
      expect(map['is_home'], false);
      expect(map['tags'], ['Pressing tốt', 'Mất bóng']);

      final back = MatchJournal.fromJson({...map, 'id': 1});
      expect(back.opponent, 'FC Bách Khoa');
      expect(back.result, 'Thắng');
      expect(back.scoreLabel, '3 - 1');
      expect(back.strengths, ['Pressing tốt']);
      expect(back.weaknesses, ['Mất bóng']);
    });

    test('Đọc được dòng cũ chưa có cột v2', () {
      final legacy = MatchJournal.fromJson({
        'id': 2,
        'user_id': 'u',
        'date': '2026-11-01',
        'match_type': 'Trận đấu',
        'rating': 3,
        'goals': 1,
        'assists': 0,
      });
      expect(legacy.opponent, isNull);
      expect(legacy.hasScore, isFalse);
      expect(legacy.result, isNull);
      expect(legacy.tags, isEmpty);
    });

    test('Kết quả Thắng / Hòa / Thua theo tỉ số', () {
      expect(m(date: DateTime(2026), scoreFor: 2, scoreAgainst: 1).result, 'Thắng');
      expect(m(date: DateTime(2026), scoreFor: 1, scoreAgainst: 1).result, 'Hòa');
      expect(m(date: DateTime(2026), scoreFor: 0, scoreAgainst: 2).result, 'Thua');
      expect(m(date: DateTime(2026), scoreFor: 2).result, isNull);
    });

    test('So khớp đối thủ không phân biệt hoa thường, khoảng trắng', () {
      expect(MatchJournal.normalizeOpponent('  FC   Bách Khoa '), 'fc bách khoa');
    });

    test('Khóa tìm kiếm bỏ dấu tiếng Việt', () {
      expect(MatchJournal.searchKey('  FC   Bách Khoa '), 'fc bach khoa');
      expect(MatchJournal.searchKey('Đội Thủy Lợi'), 'doi thuy loi');
      expect(MatchJournal.searchKey('Mất bóng').contains(MatchJournal.searchKey('mat bong')), isTrue);
    });
  });

  group('Lịch sử đối đầu', () {
    final items = [
      m(date: DateTime(2026, 10, 1), opponent: 'FC Bách Khoa', scoreFor: 2, scoreAgainst: 1, goals: 1, rating: 4),
      m(date: DateTime(2026, 11, 1), opponent: 'fc bách khoa', scoreFor: 0, scoreAgainst: 3, rating: 2),
      m(date: DateTime(2026, 11, 15), opponent: 'FC Bách Khoa ', goals: 2, assists: 1, rating: 5),
      m(date: DateTime(2026, 11, 20), opponent: 'Thủy Lợi United', scoreFor: 1, scoreAgainst: 1),
      m(date: DateTime(2026, 11, 21), type: 'Buổi tập', opponent: 'FC Bách Khoa'),
      m(date: DateTime(2026, 11, 22)),
    ];

    test('Gộp đúng đối thủ, bỏ qua buổi tập và trận không tên', () {
      final h = MatchInsights.headToHead(items, 'FC BÁCH KHOA');
      expect(h.played, 3);
      expect(h.matches.first.date, DateTime(2026, 11, 15)); // mới nhất trước
      expect(h.wins, 1);
      expect(h.losses, 1);
      expect(h.draws, 0);
      expect(h.scored, 2);
      expect(h.winRate, 50);
      expect(h.goals, 3);
      expect(h.assists, 1);
      expect(h.teamGoalsFor, 2);
      expect(h.teamGoalsAgainst, 4);
      expect(h.avgRating, closeTo(11 / 3, 0.001));
    });

    test('Danh sách đối thủ sắp theo số lần gặp', () {
      final all = MatchInsights.allOpponents(items);
      expect(all.map((h) => h.played), [3, 1]);
      expect(all.last.opponent, 'Thủy Lợi United');
      expect(MatchInsights.opponentNames(items).length, 2);
    });

    test('Đối thủ chưa gặp trả về 0 trận', () {
      final h = MatchInsights.headToHead(items, 'Đội lạ');
      expect(h.played, 0);
      expect(h.winRate, 0);
      expect(h.avgRating, 0);
    });
  });

  group('Thẻ tình huống lặp lại', () {
    test('Chỉ xét 5 nhật ký gần nhất, cần ít nhất 2 lần', () {
      final items = [
        // cũ nhất — nằm ngoài cửa sổ 5 trận
        m(date: DateTime(2026, 11, 1), tags: ['Chuyền hỏng']),
        m(date: DateTime(2026, 11, 2), tags: ['Chuyền hỏng', 'Mất bóng']),
        m(date: DateTime(2026, 11, 3), tags: ['Mất bóng', 'Pressing tốt']),
        m(date: DateTime(2026, 11, 4), tags: ['Mất bóng', 'Hụt hơi cuối trận']),
        m(date: DateTime(2026, 11, 5), tags: ['Hụt hơi cuối trận']),
        m(date: DateTime(2026, 11, 6), tags: ['Pressing tốt']),
      ];
      final r = MatchInsights.recurringTags(items);
      expect(r.map((t) => t.toString()), ['Mất bóng×3', 'Hụt hơi cuối trận×2']);
      // Thẻ điểm mạnh không bị tính là lỗi
      expect(r.any((t) => t.tag == 'Pressing tốt'), isFalse);
    });

    test('Không có lỗi lặp lại thì trả về rỗng', () {
      final items = [
        m(date: DateTime(2026, 11, 1), tags: ['Mất bóng']),
        m(date: DateTime(2026, 11, 2), tags: ['Chuyền hỏng']),
      ];
      expect(MatchInsights.recurringTags(items), isEmpty);
    });
  });

  group('Kiểm tra form', () {
    test('Bàn + kiến tạo không vượt số bàn của đội', () {
      expect(validateScoreAgainstStats(goals: 1, assists: 1, scoreFor: 2), isNull);
      expect(validateScoreAgainstStats(goals: 2, assists: 1, scoreFor: 2), isNotNull);
      expect(validateScoreAgainstStats(goals: 5, assists: 5, scoreFor: null), isNull);
    });
  });

  group('Thẻ chia sẻ', () {
    test('Chú thích có đối thủ, tỉ số, kết quả', () {
      final c = shareCaption(m(
        date: DateTime(2026, 12, 1),
        opponent: 'FC Bách Khoa',
        scoreFor: 3,
        scoreAgainst: 1,
        goals: 2,
        rating: 5,
      ));
      expect(c, contains('Trận gặp FC Bách Khoa: 3 - 1 (Thắng)'));
      expect(c, contains('2 bàn'));
      expect(c, contains('#BallerDiscipline'));
    });

    testWidgets('MatchShareCard hiển thị tỉ số, kết quả, thẻ', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Center(
            child: MatchShareCard(
              playerName: 'Hà Văn Phong',
              journal: m(
                date: DateTime(2026, 12, 1),
                opponent: 'FC Bách Khoa',
                scoreFor: 3,
                scoreAgainst: 1,
                goals: 2,
                assists: 1,
                minutes: 90,
                isHome: true,
                tags: const ['Dứt điểm tốt', 'Mất bóng'],
              ),
            ),
          ),
        ),
      ));
      expect(find.text('3 - 1'), findsOneWidget);
      expect(find.text('THẮNG'), findsOneWidget);
      expect(find.text('vs FC Bách Khoa'), findsOneWidget);
      expect(find.text('Dứt điểm tốt'), findsOneWidget);
      expect(find.text("90'"), findsOneWidget);
      expect(find.textContaining('SÂN NHÀ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('HeadToHeadView hiển thị thành tích đối đầu', (tester) async {
    final items = [
      m(date: DateTime(2026, 10, 1), opponent: 'FC Bách Khoa', scoreFor: 2, scoreAgainst: 1, goals: 1),
      m(date: DateTime(2026, 11, 1), opponent: 'FC Bách Khoa', scoreFor: 0, scoreAgainst: 3),
    ];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: HeadToHeadView(h2h: MatchInsights.headToHead(items, 'FC Bách Khoa'))),
    ));
    expect(find.text('VS FC BÁCH KHOA'), findsOneWidget);
    expect(find.text('1 Thắng'), findsOneWidget);
    expect(find.text('1 Thua'), findsOneWidget);
    expect(find.textContaining('tỉ lệ thắng 50%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Form v2 dựng đủ trường mới trên màn hình điện thoại', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    // Client giả, không gọi mạng: form chỉ dùng service khi bấm Lưu.
    final client = SupabaseClient(
      'http://localhost',
      'test-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    final service = MatchJournalService(client: client);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: MatchJournalForm(
          existing: m(
            id: 1,
            date: DateTime(2026, 12, 1),
            opponent: 'FC Bách Khoa',
            scoreFor: 2,
            scoreAgainst: 2,
            tags: const ['Mất bóng'],
          ),
          service: service,
          userId: 'u',
          opponentSuggestions: const ['FC Bách Khoa', 'Thủy Lợi United'],
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Thông tin trận đấu'), findsOneWidget);
    expect(find.text('FC Bách Khoa'), findsOneWidget);
    expect(find.text('Hòa'), findsOneWidget); // kết quả suy ra từ tỉ số 2-2
    expect(find.text('Sân nhà'), findsOneWidget);
    expect(find.text('Thẻ tình huống'), findsOneWidget);
    expect(find.text('Mất bóng'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
