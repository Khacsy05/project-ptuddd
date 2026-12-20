import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/ai_coach/models/coach_message.dart';
import 'package:src/features/ai_coach/models/player_context_summary.dart';
import 'package:src/features/ai_coach/services/ai_coach_service.dart';
import 'package:src/features/ai_coach/services/player_context_aggregator.dart';

void main() {
  test('PlayerContextAggregator trả ngữ cảnh mặc định an toàn khi chưa khởi tạo Supabase',
      () async {
    final aggregator = PlayerContextAggregator();
    final ctx1 = await aggregator.loadForUser('');
    final ctx2 = await aggregator.loadForUser('u1');

    expect(ctx1.position, 'Tiền đạo');
    expect(ctx2.activeInjuries, isEmpty);
  });

  test('AiCoachService dùng ai_cloud khi cloudInvoker thành công', () async {
    final service = AiCoachService(
      cloudInvoker: (question, context, history) async {
        return 'Hãy luyện 3 hiệp dứt điểm 1 chạm.';
      },
    );

    final result = await service.askCoach(
      userId: 'u1',
      question: 'Tập gì hôm nay?',
      context: const PlayerContextSummary(position: 'Tiền đạo'),
    );

    expect(result.userMessage.isUser, isTrue);
    expect(result.coachMessage.source, CoachMessage.sourceCloudAi);
    expect(result.coachMessage.isCloudAi, isTrue);
    expect(result.coachMessage.content, 'Hãy luyện 3 hiệp dứt điểm 1 chạm.');
    expect(result.cloudSynced, isFalse);
  });

  test('AiCoachService tự fallback sang smart_coach khi cloud lỗi, rỗng hoặc timeout',
      () async {
    final errorService = AiCoachService(
      cloudInvoker: (_, __, ___) async => throw StateError('503'),
    );
    final errorRes = await errorService.askCoach(
      userId: 'u1',
      question: 'Gợi ý bài tập',
      context: const PlayerContextSummary(
        position: 'Tiền vệ',
        activeInjuries: ['Đau cổ chân (Cổ chân - Nhẹ)'],
      ),
    );
    expect(errorRes.coachMessage.source, CoachMessage.sourceSmartCoach);
    expect(errorRes.coachMessage.content, contains('Đau cổ chân'));
    expect(errorRes.cloudError, isNotNull);
    expect(errorRes.cloudError, contains('503'));

    final emptyService = AiCoachService(
      cloudInvoker: (_, __, ___) async => '   ',
    );
    final emptyRes = await emptyService.askCoach(
      userId: 'u1',
      question: 'Gợi ý bài tập',
      context: const PlayerContextSummary(position: 'Hậu vệ'),
    );
    expect(emptyRes.coachMessage.source, CoachMessage.sourceSmartCoach);
    expect(emptyRes.coachMessage.content, contains('Hậu vệ'));

    final timeoutService = AiCoachService(
      cloudTimeout: const Duration(milliseconds: 20),
      cloudInvoker: (_, __, ___) async {
        await Future<void>.delayed(const Duration(milliseconds: 120));
        return 'Trễ quá';
      },
    );
    final timeoutRes = await timeoutService.askCoach(
      userId: 'u1',
      question: 'Gợi ý bài tập',
      context: const PlayerContextSummary(position: 'Thủ môn'),
    );
    expect(timeoutRes.coachMessage.source, CoachMessage.sourceSmartCoach);
    expect(timeoutRes.coachMessage.content, contains('Thủ môn'));
  });

  test('loadHistory và clearHistory không crash khi chưa có Supabase', () async {
    final service = AiCoachService();
    final history = await service.loadHistory('u1');
    expect(history.messages, isEmpty);
    expect(history.cloudSynced, isFalse);

    final cleared = await service.clearHistory('u1');
    expect(cleared, isFalse);
  });

  test('formatCloudError rút gọn thông báo lỗi Gemini nhiều dòng thành 1 dòng rõ ràng',
      () {
    const rawDetail = {
      'error': 'Upstream Gemini error',
      'detail': '{\n  "error": {\n    "code": 400,\n    "message": "API key not valid."\n  }\n}',
    };
    final formatted = AiCoachService.formatCloudError(503, rawDetail, null);
    expect(formatted, contains('API key not valid.'));
    expect(formatted, isNot(contains('\n')));
  });
}
