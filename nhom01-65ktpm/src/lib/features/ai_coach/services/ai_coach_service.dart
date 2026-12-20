import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../main.dart';
import '../models/coach_message.dart';
import '../models/player_context_summary.dart';
import 'player_context_aggregator.dart';
import 'smart_coach_engine.dart';

typedef CoachCloudInvoker = Future<String?> Function(
  String question,
  PlayerContextSummary context,
  List<CoachMessage> history,
);

/// Kết quả tải lịch sử chat từ Supabase.
class CoachHistoryResult {
  final List<CoachMessage> messages;
  final bool cloudSynced;

  const CoachHistoryResult({
    required this.messages,
    required this.cloudSynced,
  });
}

/// Kết quả một lượt hỏi đáp với Trợ lý HLV Ảo.
class CoachAskResult {
  final CoachMessage userMessage;
  final CoachMessage coachMessage;
  final bool cloudSynced;
  final String? cloudError;

  const CoachAskResult({
    required this.userMessage,
    required this.coachMessage,
    required this.cloudSynced,
    this.cloudError,
  });
}

/// Dịch vụ điều phối Hybrid AI (Supabase Edge Function + SmartCoachEngine dự phòng).
class AiCoachService {
  final SupabaseClient? _client;
  final SmartCoachEngine _smartEngine;
  final PlayerContextAggregator _contextAggregator;
  final CoachCloudInvoker? _customCloudInvoker;
  final Duration cloudTimeout;

  AiCoachService({
    SupabaseClient? client,
    SmartCoachEngine? smartEngine,
    PlayerContextAggregator? contextAggregator,
    CoachCloudInvoker? cloudInvoker,
    this.cloudTimeout = const Duration(seconds: 20),
  })  : _client = client ?? _tryDefaultClient(),
        _smartEngine = smartEngine ?? const SmartCoachEngine(),
        _contextAggregator =
            contextAggregator ?? PlayerContextAggregator(client: client),
        _customCloudInvoker = cloudInvoker;

  static SupabaseClient? _tryDefaultClient() {
    try {
      return Supabase.instance.isInitialized ? supabase : null;
    } catch (_) {
      return null;
    }
  }

  Future<PlayerContextSummary> loadContext(String userId) {
    return _contextAggregator.loadForUser(userId);
  }

  Future<CoachHistoryResult> loadHistory(String userId) async {
    final client = _client;
    if (client == null || userId.trim().isEmpty) {
      return const CoachHistoryResult(messages: [], cloudSynced: false);
    }

    try {
      final rows = await client
          .from('coach_messages')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: true)
          .order('id', ascending: true)
          .limit(50);
      final items = (rows as List)
          .map((row) => CoachMessage.fromJson(row as Map<String, dynamic>))
          .toList();
      return CoachHistoryResult(messages: items, cloudSynced: true);
    } catch (_) {
      return const CoachHistoryResult(messages: [], cloudSynced: false);
    }
  }

  Future<CoachAskResult> askCoach({
    required String userId,
    required String question,
    required PlayerContextSummary context,
    List<CoachMessage> recentHistory = const [],
  }) async {
    final trimmedQuestion = question.trim();
    final userMsg = CoachMessage(
      userId: userId,
      role: CoachMessage.roleUser,
      content: trimmedQuestion,
      source: CoachMessage.sourceSmartCoach,
    );

    final userSaved = await _tryPersistMessage(userMsg);

    String? cloudReply;
    String? cloudError;
    try {
      cloudReply = await _invokeCloud(
        trimmedQuestion,
        context,
        recentHistory,
      ).timeout(cloudTimeout);
      if (cloudReply == null || cloudReply.trim().isEmpty) {
        cloudError = 'Edge Function trả về rỗng';
      }
    } on FunctionException catch (e) {
      cloudReply = null;
      cloudError = formatCloudError(e.status, e.details, e.reasonPhrase);
      debugPrint('AI Cloud FunctionException: $cloudError');
    } catch (e) {
      cloudReply = null;
      cloudError = '$e';
      debugPrint('AI Cloud fallback error: $cloudError');
    }

    final useCloud = cloudReply != null && cloudReply.trim().isNotEmpty;
    final replyText = useCloud
        ? cloudReply.trim()
        : _smartEngine.generateReply(trimmedQuestion, context);

    final coachMsg = CoachMessage(
      userId: userId,
      role: CoachMessage.roleCoach,
      content: replyText,
      source: useCloud
          ? CoachMessage.sourceCloudAi
          : CoachMessage.sourceSmartCoach,
    );

    final coachSaved = await _tryPersistMessage(coachMsg);

    return CoachAskResult(
      userMessage: userSaved ?? userMsg,
      coachMessage: coachSaved ?? coachMsg,
      cloudSynced: userSaved != null && coachSaved != null,
      cloudError: useCloud ? null : cloudError,
    );
  }

  Future<bool> clearHistory(String userId) async {
    final client = _client;
    if (client == null || userId.trim().isEmpty) return false;
    try {
      await client.from('coach_messages').delete().eq('user_id', userId);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String?> _invokeCloud(
    String question,
    PlayerContextSummary context,
    List<CoachMessage> recentHistory,
  ) async {
    final customInvoker = _customCloudInvoker;
    if (customInvoker != null) {
      return customInvoker(question, context, recentHistory);
    }

    final client = _client;
    if (client == null) return null;

    final trimmedHistory = recentHistory.length > 10
        ? recentHistory.sublist(recentHistory.length - 10)
        : recentHistory;

    final response = await client.functions.invoke(
      'ai-coach',
      body: {
        'question': question,
        'context': context.toJson(),
        'history': trimmedHistory
            .map((m) => {'role': m.role, 'content': m.content})
            .toList(),
      },
    );

    if (response.status != 200) {
      throw StateError('HTTP ${response.status}: ${response.data}');
    }

    final data = response.data;
    if (data is Map) {
      return data['reply']?.toString();
    }
    if (data is String && data.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map) return decoded['reply']?.toString();
      } catch (_) {}
    }
    return null;
  }

  static String formatCloudError(
    int status,
    dynamic details,
    String? reasonPhrase,
  ) {
    String? extracted;
    if (details is Map) {
      final rawDetail = details['detail'];
      if (rawDetail is String) {
        try {
          final parsed = jsonDecode(rawDetail);
          if (parsed is Map && parsed['error'] is Map) {
            final err = parsed['error'] as Map;
            extracted = 'Gemini ${err['code'] ?? status}: ${err['message'] ?? rawDetail}';
          }
        } catch (_) {}
      }
      extracted ??= details['error']?.toString() ?? details.toString();
    } else if (details != null) {
      extracted = details.toString();
    }
    final text = (extracted ?? reasonPhrase ?? 'Lỗi Edge Function')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return 'HTTP $status: $text';
  }

  Future<CoachMessage?> _tryPersistMessage(CoachMessage message) async {
    final client = _client;
    if (client == null || message.userId.trim().isEmpty) return null;
    try {
      final row = await client
          .from('coach_messages')
          .insert(message.toJson())
          .select()
          .single();
      return CoachMessage.fromJson(row);
    } catch (_) {
      return null;
    }
  }
}
