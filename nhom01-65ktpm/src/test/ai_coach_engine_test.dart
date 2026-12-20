import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/ai_coach/models/coach_message.dart';
import 'package:src/features/ai_coach/models/player_context_summary.dart';
import 'package:src/features/ai_coach/services/smart_coach_engine.dart';

void main() {
  group('CoachMessage & PlayerContextSummary', () {
    test('toJson và fromJson khớp cột coach_messages và xử lý null an toàn', () {
      final msg = CoachMessage(
        userId: 'u1',
        role: 'coach',
        content: 'Hãy tập chuyền 1 chạm 15 phút.',
        source: 'ai_cloud',
        createdAt: DateTime(2026, 12, 20, 20, 30),
      );
      final map = msg.toJson();
      expect(map.containsKey('id'), isFalse);
      expect(map['user_id'], 'u1');
      expect(map['role'], 'coach');
      expect(map['source'], 'ai_cloud');

      final parsed = CoachMessage.fromJson({
        ...map,
        'id': 7,
        'source': null,
        'created_at': null,
      });
      expect(parsed.id, 7);
      expect(parsed.source, 'smart_coach');
      expect(parsed.isUser, isFalse);
      expect(parsed.isCloudAi, isFalse);
      expect(msg.isCloudAi, isTrue);
    });

    test('PlayerContextSummary.toJson phản ánh đầy đủ thông số cầu thủ', () {
      const ctx = PlayerContextSummary(
        position: 'Tiền vệ',
        preferredFoot: 'Chân trái',
        clubTeam: 'FC 65KTPM',
        latestBmi: 22.1,
        readinessScore: 4,
        sleepHours: 7.5,
        activeInjuries: ['Lật cổ chân (Cổ chân - Trung bình)'],
        recentMatchesCount: 3,
        avgMatchRating: 4.3,
        totalGoals: 2,
        totalAssists: 4,
        latestFormation: '7v7 2-3-1',
        weeklyDrillMinutes: 120,
      );
      expect(ctx.hasActiveInjury, isTrue);
      final json = ctx.toJson();
      expect(json['position'], 'Tiền vệ');
      expect(json['active_injuries'], ['Lật cổ chân (Cổ chân - Trung bình)']);
      expect(json['latest_formation'], '7v7 2-3-1');
    });
  });

  group('SmartCoachEngine', () {
    const engine = SmartCoachEngine();

    test('ưu tiên cảnh báo an toàn chấn thương trước khi gợi ý bài tập', () {
      const injuredCtx = PlayerContextSummary(
        position: 'Tiền đạo',
        readinessScore: 5,
        activeInjuries: ['Lật cổ chân phải (Cổ chân - Trung bình)'],
      );

      final reply = engine.generateReply('Gợi ý bài tập thể lực hôm nay', injuredCtx);
      expect(reply, contains('Lật cổ chân phải'));
      expect(reply.toLowerCase(), contains('tránh'));
    });

    test('khuyên giảm tải khi sẵn sàng thấp hoặc thiếu ngủ', () {
      const tiredCtx = PlayerContextSummary(
        position: 'Hậu vệ',
        readinessScore: 2,
        sleepHours: 5.0,
      );

      final reply = engine.generateReply('Hôm nay nên tập gì?', tiredCtx);
      expect(reply, contains('giảm tải'));
    });

    test('cá nhân hóa theo vị trí, phong độ và sơ đồ chiến thuật', () {
      const fitCtx = PlayerContextSummary(
        position: 'Tiền đạo',
        readinessScore: 5,
        sleepHours: 8.0,
        recentMatchesCount: 4,
        avgMatchRating: 4.5,
        totalGoals: 5,
        totalAssists: 2,
        latestFormation: '7v7 2-3-1',
        weeklyDrillMinutes: 95,
      );

      final drillReply = engine.generateReply('Gợi ý bài tập dứt điểm', fitCtx);
      expect(drillReply, contains('Tiền đạo'));

      final tacticReply = engine.generateReply('Lời khuyên cho sơ đồ của tôi', fitCtx);
      expect(tacticReply, contains('7v7 2-3-1'));

      final formReply = engine.generateReply('Đánh giá phong độ gần đây', fitCtx);
      expect(formReply, contains('4.5'));
      expect(formReply, contains('5 bàn'));
    });

    test('trả lời chào hỏi an toàn khi câu hỏi rỗng', () {
      const ctx = PlayerContextSummary(position: 'Thủ môn');
      final reply = engine.generateReply('   ', ctx);
      expect(reply, contains('Thủ môn'));
    });
  });
}
