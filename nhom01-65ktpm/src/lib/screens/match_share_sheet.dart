import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../models/match_journal.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';

/// Thẻ trận đấu để chia sẻ — Phân hệ 4 (Hà Văn Phong).
/// Vẽ thẻ tóm tắt một nhật ký, chụp thành ảnh PNG rồi chia sẻ qua share_plus
/// (trên web không hỗ trợ chia sẻ file thì tự tải ảnh về máy).
Future<void> showMatchShareSheet(BuildContext context, MatchJournal journal) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF0A0E17),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _MatchShareSheet(journal: journal),
  );
}

class _MatchShareSheet extends StatefulWidget {
  final MatchJournal journal;
  const _MatchShareSheet({required this.journal});

  @override
  State<_MatchShareSheet> createState() => _MatchShareSheetState();
}

class _MatchShareSheetState extends State<_MatchShareSheet> {
  final _boundaryKey = GlobalKey();
  final _shareButtonKey = GlobalKey();
  String? _playerName;
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    _loadPlayerName();
  }

  /// Lấy tên cầu thủ từ hồ sơ (Phân hệ 1) chỉ để hiển thị; lỗi thì bỏ qua.
  Future<void> _loadPlayerName() async {
    try {
      final user = AuthService().currentUser;
      if (user == null) return;
      final profile = await ProfileService().getProfile(user.id);
      if (!mounted || profile == null) return;
      setState(() => _playerName = profile.fullName);
    } catch (_) {}
  }

  Future<void> _share() async {
    setState(() => _sharing = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final boundary = _boundaryKey.currentContext!.findRenderObject()!
          as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) throw Exception('Không tạo được ảnh');

      final j = widget.journal;
      final fileName = 'tran_dau_${j.dateIso}.png';
      final box = _shareButtonKey.currentContext?.findRenderObject() as RenderBox?;
      final result = await SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(data.buffer.asUint8List(), mimeType: 'image/png', name: fileName)],
        fileNameOverrides: [fileName],
        text: shareCaption(j),
        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ));
      if (!mounted) return;
      if (result.status == ShareResultStatus.success) {
        messenger.showSnackBar(const SnackBar(content: Text('Đã chia sẻ thẻ trận đấu')));
      } else if (result.status == ShareResultStatus.unavailable) {
        messenger.showSnackBar(const SnackBar(content: Text('Đã tải ảnh thẻ trận đấu về máy')));
      }
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(
        content: Text('Không chia sẻ được: $e'),
        backgroundColor: const Color(0xFFEF4444),
      ));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF283856),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'THẺ TRẬN ĐẤU',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 14),
            Center(
              child: RepaintBoundary(
                key: _boundaryKey,
                child: MatchShareCard(journal: widget.journal, playerName: _playerName),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                key: _shareButtonKey,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.black,
                ),
                onPressed: _sharing ? null : _share,
                icon: _sharing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                      )
                    : const Icon(Icons.ios_share),
                label: Text(
                  _sharing ? 'Đang tạo ảnh...' : 'CHIA SẺ ẢNH',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chú thích văn bản đi kèm ảnh khi chia sẻ.
String shareCaption(MatchJournal j) {
  final parts = <String>[];
  if (j.matchType == 'Trận đấu' && j.hasOpponent) {
    final score = j.scoreLabel;
    parts.add(score == null
        ? 'Trận gặp ${j.opponent!.trim()}'
        : 'Trận gặp ${j.opponent!.trim()}: $score (${j.result})');
  } else {
    parts.add('${j.matchType} ngày ${j.dateLabel}');
  }
  final stats = <String>['${j.rating}/5 ⭐'];
  if (j.goals > 0) stats.add('${j.goals} bàn ⚽');
  if (j.assists > 0) stats.add('${j.assists} kiến tạo 👟');
  parts.add(stats.join(' • '));
  return '${parts.join(' — ')}\n#BallerDiscipline';
}

/// Thẻ hiển thị (cũng là nội dung được chụp thành ảnh). Kích thước cố định
/// 340×440 để ảnh xuất ra luôn cùng tỉ lệ.
class MatchShareCard extends StatelessWidget {
  final MatchJournal journal;
  final String? playerName;

  const MatchShareCard({super.key, required this.journal, this.playerName});

  static const _green = Color(0xFF10B981);
  static const _amber = Color(0xFFF59E0B);
  static const _red = Color(0xFFEF4444);
  static const _muted = Color(0xFF94A3B8);

  Color _resultColor(String? result) => switch (result) {
        'Thắng' => _green,
        'Thua' => _red,
        'Hòa' => _amber,
        _ => _muted,
      };

  @override
  Widget build(BuildContext context) {
    final j = journal;
    final hasPhoto = (j.imageUrl ?? '').startsWith('http');
    final isMatch = j.matchType == 'Trận đấu';

    return Container(
      width: 340,
      height: 440,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF283856)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F1A2B), Color(0xFF0A0E17), Color(0xFF052E22)],
        ),
      ),
      child: Stack(
        children: [
          if (hasPhoto)
            Positioned.fill(
              child: Image.network(
                j.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => const SizedBox.shrink(),
              ),
            ),
          if (hasPhoto)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.35),
                      const Color(0xFF0A0E17).withValues(alpha: 0.92),
                      const Color(0xFF0A0E17),
                    ],
                    stops: const [0, 0.45, 1],
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.sports_soccer, color: _green, size: 16),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        'BALLER DISCIPLINE',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _green,
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      j.dateLabel,
                      style: const TextStyle(color: _muted, fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    j.matchType.toUpperCase(),
                    if (j.isHome != null) j.isHome! ? 'SÂN NHÀ' : 'SÂN KHÁCH',
                  ].join(' • '),
                  style: const TextStyle(color: _muted, fontSize: 10, letterSpacing: 1),
                ),
                const Spacer(),
                if (isMatch && (j.hasOpponent || j.hasScore)) _scoreboard(j) else _trainingTitle(j),
                const SizedBox(height: 18),
                _statsRow(j),
                const SizedBox(height: 14),
                _tagsWrap(j),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        [
                          if ((playerName ?? '').trim().isNotEmpty) playerName!.trim(),
                          if ((j.position ?? '').isNotEmpty) j.position!,
                        ].join(' • '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                      ),
                    ),
                    const Text('#BallerDiscipline', style: TextStyle(color: _muted, fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _scoreboard(MatchJournal j) {
    final result = j.result;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (result != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: _resultColor(result).withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _resultColor(result)),
            ),
            child: Text(
              result.toUpperCase(),
              style: TextStyle(color: _resultColor(result), fontWeight: FontWeight.w900, fontSize: 11),
            ),
          ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 190),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomLeft,
                child: Text(
                  j.scoreLabel ?? '–',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 52,
                    height: 1,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  j.hasOpponent ? 'vs ${j.opponent!.trim()}' : '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _trainingTitle(MatchJournal j) {
    return Text(
      j.matchType == 'Buổi tập' ? 'BUỔI TẬP\nHOÀN THÀNH' : 'TRẬN ĐẤU',
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 32, height: 1.05),
    );
  }

  Widget _statsRow(MatchJournal j) {
    Widget stat(String value, String label, Color color) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 20)),
              ),
              Text(label, style: const TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.w600)),
            ],
          ),
        );
    return Row(
      children: [
        stat('${j.rating}/5 ★', 'Phong độ', _amber),
        if (j.matchType == 'Trận đấu') ...[
          stat('${j.goals}', 'Bàn thắng', _green),
          stat('${j.assists}', 'Kiến tạo', const Color(0xFF38BDF8)),
        ],
        if (j.minutesPlayed != null) stat("${j.minutesPlayed}'", 'Thi đấu', Colors.white),
      ],
    );
  }

  Widget _tagsWrap(MatchJournal j) {
    // Thẻ chia sẻ ưu tiên điểm mạnh; chỉ hiện tối đa 4 thẻ cho gọn.
    final shown = [...j.strengths, ...j.weaknesses].take(4).toList();
    if (shown.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final t in shown)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: (MatchJournal.strengthTags.contains(t) ? _green : _red).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              t,
              style: TextStyle(
                color: MatchJournal.strengthTags.contains(t) ? _green : const Color(0xFFFCA5A5),
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}
