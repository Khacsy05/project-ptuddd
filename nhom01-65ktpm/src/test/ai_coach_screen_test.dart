import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/ai_coach/models/coach_message.dart';
import 'package:src/features/ai_coach/models/player_context_summary.dart';
import 'package:src/features/ai_coach/services/ai_coach_service.dart';
import 'package:src/features/ai_coach/services/smart_coach_engine.dart';
import 'package:src/features/ai_coach/views/ai_coach_screen.dart';

class _FakeAiCoachService extends AiCoachService {
  final PlayerContextSummary fakeContext;
  final List<CoachMessage> storedMessages;
  final bool fakeCloudSynced;
  final bool useCloudReply;
  int askCalls = 0;

  _FakeAiCoachService({
    required this.fakeContext,
    List<CoachMessage>? initialMessages,
    this.fakeCloudSynced = true,
    this.useCloudReply = false,
  }) : storedMessages = List.of(initialMessages ?? []);

  @override
  Future<PlayerContextSummary> loadContext(String userId) async => fakeContext;

  @override
  Future<CoachHistoryResult> loadHistory(String userId) async {
    return CoachHistoryResult(
      messages: List.of(storedMessages),
      cloudSynced: fakeCloudSynced,
    );
  }

  @override
  Future<CoachAskResult> askCoach({
    required String userId,
    required String question,
    required PlayerContextSummary context,
    List<CoachMessage> recentHistory = const [],
  }) async {
    askCalls++;
    final userMsg = CoachMessage(
      userId: userId,
      role: CoachMessage.roleUser,
      content: question.trim(),
    );
    final coachText = useCloudReply
        ? 'Phản hồi từ AI Cloud cho ${context.position}.'
        : const SmartCoachEngine().generateReply(question, context);
    final coachMsg = CoachMessage(
      userId: userId,
      role: CoachMessage.roleCoach,
      content: coachText,
      source: useCloudReply
          ? CoachMessage.sourceCloudAi
          : CoachMessage.sourceSmartCoach,
    );
    storedMessages.addAll([userMsg, coachMsg]);
    return CoachAskResult(
      userMessage: userMsg,
      coachMessage: coachMsg,
      cloudSynced: fakeCloudSynced,
      cloudError: useCloudReply ? null : 'Edge Function 401 Invalid JWT',
    );
  }

  @override
  Future<bool> clearHistory(String userId) async {
    storedMessages.clear();
    return fakeCloudSynced;
  }
}

void main() {
  testWidgets(
      'hiển thị thanh ngữ cảnh, 4 gợi ý nhanh, gửi prompt và gắn nhãn AI Cloud',
      (tester) async {
    final service = _FakeAiCoachService(
      useCloudReply: true,
      fakeContext: const PlayerContextSummary(
        position: 'Tiền vệ',
        readinessScore: 4,
        activeInjuries: ['Căng bắp chân (Bắp chân - Nhẹ)'],
        latestFormation: '7v7 2-3-1',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: AiCoachScreen(service: service, userId: 'u1')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Vị trí: Tiền vệ'), findsOneWidget);
    expect(find.text('Sẵn sàng: 4/5'), findsOneWidget);
    expect(find.text('Chấn thương: 1'), findsOneWidget);
    expect(find.text('Sơ đồ: 7v7 2-3-1'), findsOneWidget);

    expect(find.text('Gợi ý bài tập hôm nay'), findsOneWidget);
    expect(find.text('Đánh giá phong độ gần đây'), findsOneWidget);
    expect(find.text('Tư vấn phục hồi & thể lực'), findsOneWidget);
    expect(find.text('Lời khuyên cho sơ đồ của tôi'), findsOneWidget);

    await tester.tap(find.text('Gợi ý bài tập hôm nay'));
    await tester.pumpAndSettle();

    expect(service.askCalls, 1);
    expect(find.text('AI Cloud'), findsOneWidget);
    expect(find.text('Phản hồi từ AI Cloud cho Tiền vệ.'), findsOneWidget);
  });

  testWidgets(
      'chặn gửi chuỗi rỗng, hiện banner khi chưa sync cloud, fallback Smart Coach và xóa lịch sử',
      (tester) async {
    final service = _FakeAiCoachService(
      fakeCloudSynced: false,
      useCloudReply: false,
      fakeContext: const PlayerContextSummary(position: 'Tiền đạo'),
    );

    await tester.pumpWidget(
      MaterialApp(home: AiCoachScreen(service: service, userId: 'u1')),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('phiên trò chuyện hiện tại'),
      findsOneWidget,
    );

    await tester.enterText(find.byKey(const Key('ai_coach_input')), '   ');
    await tester.tap(find.byKey(const Key('ai_coach_send_button')));
    await tester.pumpAndSettle();
    expect(service.askCalls, 0);

    await tester.enterText(
      find.byKey(const Key('ai_coach_input')),
      'Tập gì hôm nay?',
    );
    await tester.tap(find.byKey(const Key('ai_coach_send_button')));
    await tester.pumpAndSettle();

    expect(service.askCalls, 1);
    expect(find.text('Smart Coach'), findsOneWidget);
    expect(find.textContaining('401 Invalid JWT'), findsOneWidget);

    await tester.tap(find.byKey(const Key('ai_coach_clear_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();

    expect(service.storedMessages, isEmpty);
    expect(find.text('Gợi ý bài tập hôm nay'), findsOneWidget);
  });
}
