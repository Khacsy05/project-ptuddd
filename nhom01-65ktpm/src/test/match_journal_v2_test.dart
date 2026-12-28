import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/models/match_insights.dart';
import 'package:src/models/match_journal.dart';
import 'package:src/models/player_profile_model.dart';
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
  String? position,
  String? review,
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
      position: position,
      reviewContent: review,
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
              profile: const PlayerProfileModel(id: 'u', fullName: 'Hà Văn Phong', jerseyNumber: 9),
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
      expect(find.text('FC Bách Khoa'), findsOneWidget);
      expect(find.text('FC 65KTPM'), findsOneWidget);
      expect(find.text('CÚ ĐÚP'), findsOneWidget);
      expect(find.text('Góp công 3/3 bàn của đội'), findsOneWidget);
      expect(find.textContaining('Số áo 9'), findsOneWidget);
      expect(find.text('Dứt điểm tốt'), findsOneWidget);
      expect(find.text("90'"), findsOneWidget);
      expect(find.textContaining('SÂN NHÀ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('Danh hiệu trận', () {
      final d = DateTime(2026, 12, 1);
      expect(matchHighlight(m(date: d, goals: 3)), 'HAT-TRICK');
      expect(matchHighlight(m(date: d, goals: 5)), '5 BÀN MỘT TRẬN');
      expect(matchHighlight(m(date: d, goals: 1, assists: 1)), 'GHI BÀN & KIẾN TẠO');
      expect(matchHighlight(m(date: d, position: 'Thủ môn', scoreFor: 1, scoreAgainst: 0)), 'GIỮ SẠCH LƯỚI');
      // Chưa ghi tỉ số thì không được coi là giữ sạch lưới.
      expect(matchHighlight(m(date: d, position: 'Thủ môn')), isNull);
      expect(matchHighlight(m(date: d, position: 'Tiền đạo', scoreFor: 1, scoreAgainst: 0)), isNull);
    });

    test('Góp công bàn thắng chỉ hiện khi số liệu khớp', () {
      final d = DateTime(2026, 12, 1);
      expect(goalContribution(m(date: d, goals: 1, assists: 1, scoreFor: 4, scoreAgainst: 0)),
          'Góp công 2/4 bàn của đội');
      expect(goalContribution(m(date: d, goals: 1)), isNull);
      expect(goalContribution(m(date: d, goals: 3, scoreFor: 1, scoreAgainst: 0)), isNull);
    });

    test('Dòng đối đầu chỉ tính đến ngày của trận', () {
      final a = m(date: DateTime(2026, 10, 1), opponent: 'FC Bách Khoa', scoreFor: 2, scoreAgainst: 1);
      final b = m(date: DateTime(2026, 11, 1), opponent: 'fc bách khoa', scoreFor: 0, scoreAgainst: 3);
      expect(headToHeadLine(a, [a, b]), 'Lần đầu gặp đối thủ này');
      expect(headToHeadLine(b, [a, b]), 'Đã gặp 2 lần: 1 thắng, 0 hòa, 1 thua');
      expect(headToHeadLine(m(date: DateTime(2026, 10, 1)), [a, b]), isNull);
    });

    test('Viết tắt tên đội', () {
      expect(MatchShareCard.teamInitials('FC Bách Khoa'), 'BK');
      expect(MatchShareCard.teamInitials('FC'), 'FC');
      expect(MatchShareCard.teamInitials('  '), '?');
    });

    testWidgets('Thẻ đầy dữ liệu và tên dài không tràn; ẩn được phần riêng tư', (tester) async {
      tester.view.physicalSize = const Size(390, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final j = m(
        date: DateTime(2026, 12, 1),
        opponent: 'Câu lạc bộ bóng đá Trường Đại học Xây Dựng Hà Nội',
        scoreFor: 12,
        scoreAgainst: 10,
        goals: 4,
        assists: 3,
        minutes: 120,
        isHome: false,
        position: 'Tiền đạo',
        review: 'Nhận xét rất dài ' * 20,
        tags: [...MatchJournal.strengthTags, ...MatchJournal.weaknessTags],
      );
      Widget card(bool show) => MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Center(
                  child: MatchShareCard(
                    journal: j,
                    history: [j],
                    profile: const PlayerProfileModel(
                      id: 'u',
                      fullName: 'Nguyễn Hoàng Trần Minh Phương Anh Tuấn',
                      clubTeam: 'Đội bóng khoa Công nghệ thông tin 65KTPM',
                    ),
                    showReview: show,
                    showWeaknesses: show,
                  ),
                ),
              ),
            ),
          );
      await tester.pumpWidget(card(true));
      expect(tester.takeException(), isNull);
      expect(find.textContaining('Nhận xét rất dài'), findsOneWidget);
      expect(find.text('Mất bóng'), findsOneWidget);
      await tester.pumpWidget(card(false));
      expect(find.textContaining('Nhận xét rất dài'), findsNothing);
      expect(find.text('CẦN CẢI THIỆN'), findsNothing);
      expect(find.text('Dứt điểm tốt'), findsOneWidget);
    });
  });

  testWidgets('Bảng chia sẻ: ẩn nhận xét được và chụp ra ảnh PNG', (tester) async {
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final j = m(
      date: DateTime(2026, 12, 1),
      opponent: 'FC Bách Khoa',
      scoreFor: 1,
      scoreAgainst: 3,
      review: 'Thể lực đuối',
      tags: const ['Mất bóng'],
    );
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showMatchShareSheet(context, j, history: [j]),
            child: const Text('mở'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Thể lực đuối'), findsOneWidget);
    await tester.tap(find.text('Hiện nhận xét'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Thể lực đuối'), findsNothing);
    expect(find.text('Mất bóng'), findsOneWidget);

    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.ancestor(of: find.byType(MatchShareCard), matching: find.byType(RepaintBoundary)).first,
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 3);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      expect(image.width, 340 * 3);
      expect(png!.lengthInBytes, greaterThan(1000));
      image.dispose();
    });
    expect(tester.takeException(), isNull);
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
