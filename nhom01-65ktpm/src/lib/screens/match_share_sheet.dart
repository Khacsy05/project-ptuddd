import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../models/match_insights.dart';
import '../models/match_journal.dart';
import '../models/player_profile_model.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';

/// Thẻ trận đấu để chia sẻ — Phân hệ 4 (Hà Văn Phong).
/// Vẽ thẻ tóm tắt một nhật ký, chụp thành ảnh PNG rồi chia sẻ qua share_plus
/// (trên web không hỗ trợ chia sẻ file thì tự tải ảnh về máy).
/// [history]: toàn bộ nhật ký, dùng để ghi thành tích đối đầu lên thẻ.
Future<void> showMatchShareSheet(
  BuildContext context,
  MatchJournal journal, {
  List<MatchJournal> history = const [],
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF0A0E17),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _MatchShareSheet(journal: journal, history: history),
  );
}

class _MatchShareSheet extends StatefulWidget {
  final MatchJournal journal;
  final List<MatchJournal> history;
  const _MatchShareSheet({required this.journal, required this.history});

  @override
  State<_MatchShareSheet> createState() => _MatchShareSheetState();
}

class _MatchShareSheetState extends State<_MatchShareSheet> {
  final _boundaryKey = GlobalKey();
  final _shareButtonKey = GlobalKey();
  PlayerProfileModel? _profile;
  bool _sharing = false;
  bool _showReview = true;
  bool _showWeaknesses = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  /// Lấy tên, đội, số áo, ảnh đại diện từ hồ sơ (Phân hệ 1) chỉ để hiển thị; lỗi thì bỏ qua.
  Future<void> _loadProfile() async {
    try {
      final user = AuthService().currentUser;
      if (user == null) return;
      final profile = await ProfileService().getProfile(user.id);
      if (!mounted || profile == null) return;
      setState(() => _profile = profile);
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
    final hasReview = (widget.journal.reviewContent ?? '').trim().isNotEmpty;
    final hasWeaknesses = widget.journal.weaknesses.isNotEmpty;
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
                child: MatchShareCard(
                  journal: widget.journal,
                  profile: _profile,
                  history: widget.history,
                  showReview: _showReview,
                  showWeaknesses: _showWeaknesses,
                ),
              ),
            ),
            if (hasReview || hasWeaknesses) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  if (hasReview)
                    FilterChip(
                      label: const Text('Hiện nhận xét'),
                      selected: _showReview,
                      onSelected: _sharing ? null : (v) => setState(() => _showReview = v),
                    ),
                  if (hasWeaknesses)
                    FilterChip(
                      label: const Text('Hiện điểm cần cải thiện'),
                      selected: _showWeaknesses,
                      onSelected: _sharing ? null : (v) => setState(() => _showWeaknesses = v),
                    ),
                ],
              ),
            ],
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

/// Danh hiệu của riêng trận này, suy ra từ số liệu đã ghi (null nếu không có).
/// Chỉ dùng trên thẻ, không lưu lại và không cộng dồn.
String? matchHighlight(MatchJournal j) {
  if (j.matchType != 'Trận đấu') return j.rating == 5 ? 'BUỔI TẬP XUẤT SẮC' : null;
  if (j.goals >= 4) return '${j.goals} BÀN MỘT TRẬN';
  if (j.goals == 3) return 'HAT-TRICK';
  if (j.goals == 2) return 'CÚ ĐÚP';
  if (j.goals == 1 && j.assists >= 1) return 'GHI BÀN & KIẾN TẠO';
  if (j.assists >= 2) return 'NGƯỜI KIẾN THIẾT';
  final defends = j.position == 'Thủ môn' || j.position == 'Hậu vệ';
  if (defends && j.scoreAgainst == 0) return 'GIỮ SẠCH LƯỚI';
  if (j.rating == 5) return 'PHONG ĐỘ ĐỈNH CAO';
  return null;
}

/// "Góp công 3/4 bàn của đội" — null khi thiếu tỉ số hoặc số liệu không khớp.
String? goalContribution(MatchJournal j) {
  final team = j.scoreFor ?? 0;
  final mine = j.goals + j.assists;
  if (j.matchType != 'Trận đấu' || mine == 0 || team == 0 || mine > team) return null;
  return 'Góp công $mine/$team bàn của đội';
}

/// Thành tích đối đầu tính đến ngày của trận này; null nếu chưa đủ dữ liệu.
String? headToHeadLine(MatchJournal j, List<MatchJournal> history) {
  if (j.matchType != 'Trận đấu' || !j.hasOpponent) return null;
  final h = MatchInsights.headToHead(
    history.where((m) => !m.date.isAfter(j.date)).toList(),
    j.opponent!,
  );
  if (h.played == 0) return null;
  if (h.played == 1) return 'Lần đầu gặp đối thủ này';
  if (h.scored == 0) return 'Đã gặp ${h.played} lần';
  return 'Đã gặp ${h.played} lần: ${h.wins} thắng, ${h.draws} hòa, ${h.losses} thua';
}

/// Thẻ hiển thị (cũng là nội dung được chụp thành ảnh). Rộng cố định 340,
/// chiều cao theo nội dung để không có khoảng trống thừa.
class MatchShareCard extends StatelessWidget {
  final MatchJournal journal;
  final PlayerProfileModel? profile;

  /// Toàn bộ nhật ký của người dùng, để tính thành tích đối đầu.
  final List<MatchJournal> history;

  /// Nhận xét và điểm cần sửa là thông tin riêng nên người dùng có thể ẩn.
  final bool showReview;
  final bool showWeaknesses;

  const MatchShareCard({
    super.key,
    required this.journal,
    this.profile,
    this.history = const [],
    this.showReview = true,
    this.showWeaknesses = true,
  });

  static const _green = Color(0xFF10B981);
  static const _amber = Color(0xFFF59E0B);
  static const _red = Color(0xFFEF4444);
  static const _blue = Color(0xFF38BDF8);
  static const _muted = Color(0xFF94A3B8);
  static const _weekdays = ['Thứ 2', 'Thứ 3', 'Thứ 4', 'Thứ 5', 'Thứ 6', 'Thứ 7', 'Chủ nhật'];

  /// Màu chủ đạo của thẻ đổi theo kết quả trận.
  Color get _accent => switch (journal.result) {
        'Thua' => _red,
        'Hòa' => _amber,
        _ => _green,
      };

  bool get _isMatch => journal.matchType == 'Trận đấu';

  @override
  Widget build(BuildContext context) {
    final j = journal;
    final photo = (j.imageUrl ?? '').startsWith('http') ? j.imageUrl! : null;
    final review = (j.reviewContent ?? '').trim();
    final h2h = headToHeadLine(j, history);
    final highlight = matchHighlight(j);
    final contribution = goalContribution(j);

    return Container(
      width: 340,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accent.withValues(alpha: 0.55), width: 1.5),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.alphaBlend(_accent.withValues(alpha: 0.28), const Color(0xFF0F1A2B)),
            const Color(0xFF0F1A2B),
            const Color(0xFF0A0E17),
          ],
          stops: const [0, 0.45, 1],
        ),
      ),
      child: Stack(
        children: [
          if (photo != null) ...[
            Positioned.fill(
              child: Image.network(
                photo,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => const SizedBox.shrink(),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF0A0E17).withValues(alpha: 0.55),
                      const Color(0xFF0A0E17).withValues(alpha: 0.88),
                      const Color(0xFF0A0E17).withValues(alpha: 0.96),
                    ],
                    stops: const [0, 0.45, 1],
                  ),
                ),
              ),
            ),
          ] else
            const Positioned.fill(child: CustomPaint(painter: _CardPitchPainter())),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(j),
                const SizedBox(height: 18),
                if (_isMatch && (j.hasOpponent || j.hasScore)) _scoreboard(j) else _plainTitle(j),
                if (highlight != null) ...[
                  const SizedBox(height: 14),
                  _highlightBanner(highlight),
                ],
                const SizedBox(height: 14),
                _playerRow(j),
                const SizedBox(height: 10),
                _statsRow(j),
                if (contribution != null) ...[
                  const SizedBox(height: 10),
                  _infoLine(Icons.bolt, contribution, _amber),
                ],
                if (h2h != null) ...[
                  const SizedBox(height: 6),
                  _infoLine(Icons.compare_arrows, h2h, _blue),
                ],
                if (j.strengths.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _tagGroup('LÀM TỐT', j.strengths, _green),
                ],
                if (showWeaknesses && j.weaknesses.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _tagGroup('CẦN CẢI THIỆN', j.weaknesses, const Color(0xFFFCA5A5)),
                ],
                if (showReview && review.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _quote(review),
                ],
                const SizedBox(height: 14),
                const Text(
                  '#BallerDiscipline',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 0.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(MatchJournal j) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.sports_soccer, color: Colors.white, size: 16),
        const SizedBox(width: 6),
        const Expanded(
          child: Text(
            'BALLER DISCIPLINE',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.5),
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${_weekdays[j.date.weekday - 1]}, ${j.dateLabel}',
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              [
                j.matchType.toUpperCase(),
                if (_isMatch && j.isHome != null) j.isHome! ? 'SÂN NHÀ' : 'SÂN KHÁCH',
              ].join(' • '),
              style: const TextStyle(color: _muted, fontSize: 10, letterSpacing: 0.5),
            ),
          ],
        ),
      ],
    );
  }

  Widget _scoreboard(MatchJournal j) {
    final club = (profile?.clubTeam ?? '').trim();
    final result = j.result;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _team(club.isEmpty ? 'Đội tôi' : club, _accent)),
        SizedBox(
          width: 116,
          child: Column(
            children: [
              SizedBox(
                height: 48,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    j.scoreLabel ?? 'VS',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 44, height: 1),
                  ),
                ),
              ),
              if (result != null) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                  decoration: BoxDecoration(color: _accent, borderRadius: BorderRadius.circular(20)),
                  child: Text(
                    result.toUpperCase(),
                    style: const TextStyle(color: Color(0xFF0A0E17), fontWeight: FontWeight.w900, fontSize: 11),
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(child: _team(j.hasOpponent ? j.opponent!.trim() : 'Đối thủ', _muted)),
      ],
    );
  }

  /// Khiên đội với chữ cái đầu, kèm tên đội.
  Widget _team(String name, Color color) {
    return Column(
      children: [
        SizedBox(
          height: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.shield, color: color.withValues(alpha: 0.9), size: 48),
              Text(
                teamInitials(name),
                style: const TextStyle(color: Color(0xFF0A0E17), fontWeight: FontWeight.w900, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12, height: 1.2),
        ),
      ],
    );
  }

  /// Chữ viết tắt tên đội, bỏ từ chung "FC"/"CLB": "FC Bách Khoa" → "BK".
  static String teamInitials(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final main = words.where((w) => !const ['fc', 'clb', 'đội'].contains(w.toLowerCase())).toList();
    final use = main.isEmpty ? words : main;
    if (use.isEmpty) return '?';
    if (use.length == 1) return use.first.characters.take(2).toString().toUpperCase();
    return use.take(2).map((w) => w.characters.first).join().toUpperCase();
  }

  Widget _plainTitle(MatchJournal j) {
    return Text(
      _isMatch ? 'TRẬN ĐẤU' : 'BUỔI TẬP\nHOÀN THÀNH',
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 30, height: 1.1),
    );
  }

  Widget _highlightBanner(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFBBF24), _amber]),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.emoji_events, color: Color(0xFF0A0E17), size: 17),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF0A0E17),
                fontWeight: FontWeight.w900,
                fontSize: 13,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _playerRow(MatchJournal j) {
    final name = (profile?.fullName ?? '').trim();
    final avatar = (profile?.avatarUrl ?? '').startsWith('http') ? profile!.avatarUrl! : null;
    // Vị trí của trận này được ưu tiên hơn vị trí sở trường trong hồ sơ.
    final position = (j.position ?? '').isNotEmpty ? j.position! : (profile?.position ?? '');
    final sub = [
      if (position.isNotEmpty) position,
      if (profile != null) 'Số áo ${profile!.jerseyNumber}',
    ].join(' • ');
    const fallback = Icon(Icons.person, color: _muted, size: 22);
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(color: Color(0xFF1E293B), shape: BoxShape.circle),
          child: avatar == null
              ? fallback
              : Image.network(avatar, fit: BoxFit.cover, errorBuilder: (c, e, s) => fallback),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.isEmpty ? 'Cầu thủ' : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15),
              ),
              if (sub.isNotEmpty)
                Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _muted, fontSize: 11, fontWeight: FontWeight.w600),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          label: 'Phong độ ${j.rating} trên 5 sao',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 1; i <= 5; i++)
                Icon(i <= j.rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: i <= j.rating ? _amber : const Color(0xFF475569), size: 17),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statsRow(MatchJournal j) {
    final tiles = <Widget>[
      if (_isMatch) ...[
        _statTile('${j.goals}', 'Bàn thắng', _green),
        _statTile('${j.assists}', 'Kiến tạo', _blue),
      ] else
        _statTile('${j.rating}/5', 'Phong độ', _amber),
      if (j.minutesPlayed != null)
        _statTile("${j.minutesPlayed}'", _isMatch ? 'Thi đấu' : 'Tập luyện', Colors.white),
    ];
    return Row(
      children: [
        for (var i = 0; i < tiles.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: tiles[i]),
        ],
      ],
    );
  }

  Widget _statTile(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 22, height: 1.1)),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _infoLine(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _tagGroup(String title, List<String> tags, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final t in tags.take(4))
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(t, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
          ],
        ),
      ],
    );
  }

  Widget _quote(String review) {
    return Text(
      '“$review”',
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 12, fontStyle: FontStyle.italic, height: 1.4),
    );
  }
}

/// Nền vạch sân mờ khi nhật ký không có ảnh.
class _CardPitchPainter extends CustomPainter {
  const _CardPitchPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final y = size.height * 0.5;
    canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    canvas.drawCircle(Offset(size.width / 2, y), 70, line);
    canvas.drawRect(Rect.fromLTWH(size.width / 2 - 85, -2, 170, 62), line);
    canvas.drawRect(Rect.fromLTWH(size.width / 2 - 85, size.height - 60, 170, 62), line);
  }

  @override
  bool shouldRepaint(covariant _CardPitchPainter oldDelegate) => false;
}
