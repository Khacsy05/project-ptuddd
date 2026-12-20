import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/coach_message.dart';
import '../models/player_context_summary.dart';
import '../services/ai_coach_service.dart';
import '../widgets/coach_message_bubble.dart';

/// Màn hình Trợ Lý HLV Ảo tư vấn tập luyện theo dữ liệu cá nhân cầu thủ.
class AiCoachScreen extends StatefulWidget {
  final AiCoachService? service;
  final String userId;

  const AiCoachScreen({
    super.key,
    this.service,
    this.userId = '',
  });

  @override
  State<AiCoachScreen> createState() => _AiCoachScreenState();
}

class _AiCoachScreenState extends State<AiCoachScreen> {
  static const _bgColor = Color(0xFF0D1117);
  static const _cardColor = Color(0xFF1E293B);
  static const _primaryColor = Color(0xFF10B981);
  static const _secondaryColor = Color(0xFF38BDF8);
  static const _warningColor = Color(0xFFF59E0B);
  static const _dangerColor = Color(0xFFEF4444);

  static const List<String> _quickPrompts = [
    'Gợi ý bài tập hôm nay',
    'Đánh giá phong độ gần đây',
    'Tư vấn phục hồi & thể lực',
    'Lời khuyên cho sơ đồ của tôi',
  ];

  late final AiCoachService _service;
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  PlayerContextSummary _context = const PlayerContextSummary();
  List<CoachMessage> _messages = [];
  bool _loading = true;
  bool _sending = false;
  bool _cloudSynced = true;
  String? _lastCloudError;
  String? _authError;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AiCoachService();
    _initialize();
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  String _resolveUserId() {
    if (widget.userId.isNotEmpty) return widget.userId;
    try {
      return Supabase.instance.isInitialized
          ? (Supabase.instance.client.auth.currentUser?.id ?? '')
          : '';
    } catch (_) {
      return '';
    }
  }

  Future<void> _initialize() async {
    final uid = _resolveUserId();
    if (uid.isEmpty) {
      setState(() {
        _loading = false;
        _authError = 'Vui lòng đăng nhập để trò chuyện với Trợ lý HLV.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _authError = null;
    });

    final results = await Future.wait([
      _service.loadContext(uid),
      _service.loadHistory(uid),
    ]);

    if (!mounted) return;
    final ctx = results[0] as PlayerContextSummary;
    final history = results[1] as CoachHistoryResult;
    setState(() {
      _context = ctx;
      _messages = history.messages;
      _cloudSynced = history.cloudSynced;
      _loading = false;
    });
  }

  Future<void> _sendQuestion(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || _sending) return;

    final uid = _resolveUserId();
    if (uid.isEmpty) return;

    _inputCtrl.clear();
    setState(() => _sending = true);

    try {
      final result = await _service.askCoach(
        userId: uid,
        question: text,
        context: _context,
        recentHistory: _messages,
      );
      if (!mounted) return;
      setState(() {
        _messages = [..._messages, result.userMessage, result.coachMessage];
        _cloudSynced = _cloudSynced && result.cloudSynced;
        _lastCloudError = result.cloudError;
      });
      _scrollToBottom();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _confirmClearHistory() async {
    final uid = _resolveUserId();
    if (uid.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _cardColor,
        title: const Text('Xóa lịch sử trò chuyện?',
            style: TextStyle(color: Colors.white)),
        content: const Text(
          'Toàn bộ tin nhắn với Trợ lý HLV sẽ bị xóa.',
          style: TextStyle(color: Color(0xFF94A3B8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa', style: TextStyle(color: _dangerColor)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _service.clearHistory(uid);
    if (!mounted) return;
    setState(() {
      _messages = [];
      _lastCloudError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _cardColor,
        foregroundColor: Colors.white,
        title: const Text(
          'Trợ Lý HLV Ảo',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Làm mới dữ liệu cầu thủ',
            icon: const Icon(Icons.refresh, color: _secondaryColor),
            onPressed: _loading ? null : _initialize,
          ),
          IconButton(
            key: const Key('ai_coach_clear_button'),
            tooltip: 'Xóa lịch sử chat',
            icon: const Icon(Icons.delete_sweep_outlined, color: _dangerColor),
            onPressed: _loading ? null : _confirmClearHistory,
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: _primaryColor),
            )
          : _authError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _authError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFFCBD5E1)),
                    ),
                  ),
                )
              : Column(
                  children: [
                    _buildContextStrip(),
                    if (!_cloudSynced) _buildOfflineNotice(),
                    if (_lastCloudError != null) _buildCloudErrorBanner(),
                    Expanded(
                      child: _messages.isEmpty
                          ? _buildEmptyState()
                          : ListView.builder(
                              controller: _scrollCtrl,
                              padding: const EdgeInsets.all(16),
                              itemCount: _messages.length,
                              itemBuilder: (context, index) =>
                                  CoachMessageBubble(message: _messages[index]),
                            ),
                    ),
                    if (_sending)
                      const LinearProgressIndicator(
                        color: _primaryColor,
                        backgroundColor: _cardColor,
                        minHeight: 2,
                      ),
                    _buildInputBar(),
                  ],
                ),
    );
  }

  Widget _buildContextStrip() {
    final readiness = _context.readinessScore != null
        ? '${_context.readinessScore}/5'
        : '--';
    final formation = _context.latestFormation ?? 'Chưa có';
    final injuryCount = _context.activeInjuries.length;

    return Container(
      width: double.infinity,
      color: const Color(0xFF131B29),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _contextPill('Vị trí: ${_context.position}', _primaryColor),
            const SizedBox(width: 8),
            _contextPill('Sẵn sàng: $readiness', _secondaryColor),
            const SizedBox(width: 8),
            _contextPill(
              'Chấn thương: $injuryCount',
              injuryCount > 0 ? _dangerColor : _primaryColor,
            ),
            const SizedBox(width: 8),
            _contextPill('Sơ đồ: $formation', _warningColor),
          ],
        ),
      ),
    );
  }

  Widget _contextPill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildOfflineNotice() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      color: _warningColor.withValues(alpha: 0.14),
      child: const Text(
        'Chưa đồng bộ lịch sử lên cloud — đang dùng phiên trò chuyện hiện tại.',
        style: TextStyle(color: _warningColor, fontSize: 11),
      ),
    );
  }

  Widget _buildCloudErrorBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      color: _dangerColor.withValues(alpha: 0.14),
      child: Text(
        'AI Cloud fallback (${_lastCloudError!})',
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 11),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _primaryColor.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'HLV Sẵn Sàng Tư Vấn',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tôi đã đọc dữ liệu vị trí ${_context.position} của bạn. '
                  'Hãy chọn nhanh một chủ đề bên dưới hoặc đặt câu hỏi riêng.',
                  style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Câu hỏi gợi ý nhanh',
            style: TextStyle(
              color: Color(0xFFCBD5E1),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _quickPrompts.map((prompt) {
              return ActionChip(
                backgroundColor: _cardColor,
                side: BorderSide(color: _secondaryColor.withValues(alpha: 0.4)),
                label: Text(
                  prompt,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                onPressed: _sending ? null : () => _sendQuestion(prompt),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        decoration: const BoxDecoration(
          color: _cardColor,
          border: Border(top: BorderSide(color: Color(0xFF334155))),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('ai_coach_input'),
                controller: _inputCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                textInputAction: TextInputAction.send,
                onSubmitted: _sendQuestion,
                decoration: InputDecoration(
                  hintText: 'Hỏi HLV về bài tập, chiến thuật, hồi phục...',
                  hintStyle:
                      const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                  filled: true,
                  fillColor: _bgColor,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              key: const Key('ai_coach_send_button'),
              onPressed:
                  _sending ? null : () => _sendQuestion(_inputCtrl.text),
              style: IconButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.black,
              ),
              icon: const Icon(Icons.send_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
