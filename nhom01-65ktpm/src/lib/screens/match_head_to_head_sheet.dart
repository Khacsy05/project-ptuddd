import 'package:flutter/material.dart';

import '../models/match_insights.dart';
import '../models/match_journal.dart';

/// Lịch sử đối đầu — Phân hệ 4 (Hà Văn Phong).
/// Danh sách đối thủ đã gặp; chọn một đối thủ để xem thành tích riêng.

const _bg = Color(0xFF0A0E17);
const _card = Color(0xFF131D2E);
const _border = Color(0xFF283856);
const _muted = Color(0xFF94A3B8);
const _green = Color(0xFF10B981);
const _amber = Color(0xFFF59E0B);
const _red = Color(0xFFEF4444);

Color resultColor(String? result) => switch (result) {
      'Thắng' => _green,
      'Thua' => _red,
      'Hòa' => _amber,
      _ => _muted,
    };

/// Mở danh sách tất cả đối thủ.
Future<void> showOpponentsSheet(BuildContext context, List<MatchJournal> items) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: _bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (ctx, controller) => _OpponentsList(items: items, controller: controller),
    ),
  );
}

/// Mở thẳng lịch sử đối đầu với một đối thủ.
Future<void> showHeadToHeadSheet(BuildContext context, List<MatchJournal> items, String opponent) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: _bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (ctx, controller) => HeadToHeadView(
        h2h: MatchInsights.headToHead(items, opponent),
        controller: controller,
      ),
    ),
  );
}

Widget _handle() => Center(
      child: Container(
        width: 40,
        height: 4,
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(color: _border, borderRadius: BorderRadius.circular(2)),
      ),
    );

class _OpponentsList extends StatelessWidget {
  final List<MatchJournal> items;
  final ScrollController controller;

  const _OpponentsList({required this.items, required this.controller});

  @override
  Widget build(BuildContext context) {
    final opponents = MatchInsights.allOpponents(items);
    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        _handle(),
        const Text(
          'LỊCH SỬ ĐỐI ĐẦU',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16),
        ),
        const SizedBox(height: 4),
        Text(
          opponents.isEmpty
              ? 'Chưa có trận nào ghi tên đối thủ.'
              : '${opponents.length} đối thủ đã gặp • chạm để xem chi tiết',
          style: const TextStyle(color: _muted, fontSize: 12),
        ),
        const SizedBox(height: 14),
        if (opponents.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _border),
            ),
            child: const Text(
              'Khi ghi nhật ký Trận đấu, nhập tên đối thủ và tỉ số để theo dõi thành tích đối đầu.',
              style: TextStyle(color: _muted, fontSize: 12),
            ),
          ),
        for (final h in opponents)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: _card,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => showHeadToHeadSheet(context, items, h.opponent),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _border),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: const Color(0xFF1E293B),
                        child: Text(
                          h.opponent.characters.first.toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              h.opponent,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${h.played} trận • ${h.goals} bàn • ${h.assists} kiến tạo',
                              style: const TextStyle(color: _muted, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      _wdl(h),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right, color: _muted),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _wdl(HeadToHead h) {
    Widget pill(String text, Color color) => Container(
          margin: const EdgeInsets.only(left: 4),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800)),
        );
    if (h.scored == 0) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        pill('${h.wins}T', _green),
        pill('${h.draws}H', _amber),
        pill('${h.losses}B', _red),
      ],
    );
  }
}

/// Chi tiết đối đầu với một đối thủ.
class HeadToHeadView extends StatelessWidget {
  final HeadToHead h2h;
  final ScrollController? controller;

  const HeadToHeadView({super.key, required this.h2h, this.controller});

  @override
  Widget build(BuildContext context) {
    final h = h2h;
    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        _handle(),
        Text(
          'VS ${h.opponent.toUpperCase()}',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
        ),
        const SizedBox(height: 4),
        Text(
          h.scored == 0
              ? '${h.played} lần gặp • chưa ghi tỉ số'
              : '${h.played} lần gặp • tỉ lệ thắng ${h.winRate}%',
          style: const TextStyle(color: _muted, fontSize: 12),
        ),
        const SizedBox(height: 14),
        if (h.scored > 0) ...[
          _wdlBar(h),
          const SizedBox(height: 12),
        ],
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _stat('${h.goals}', 'Bàn của bạn', _green),
              _stat('${h.assists}', 'Kiến tạo', const Color(0xFF38BDF8)),
              _stat(h.avgRating.toStringAsFixed(1), 'Sao TB', _amber),
              if (h.scored > 0) _stat('${h.teamGoalsFor}-${h.teamGoalsAgainst}', 'Hiệu số đội', Colors.white),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'CÁC LẦN GẶP',
          style: TextStyle(color: _muted, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1),
        ),
        const SizedBox(height: 8),
        for (final m in h.matches) _matchRow(m),
      ],
    );
  }

  Widget _wdlBar(HeadToHead h) {
    final total = h.scored;
    Widget seg(int n, Color color) => n == 0
        ? const SizedBox.shrink()
        : Expanded(flex: n, child: Container(height: 10, color: color));
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Row(children: [seg(h.wins, _green), seg(h.draws, _amber), seg(h.losses, _red)]),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${h.wins} Thắng', style: const TextStyle(color: _green, fontSize: 11, fontWeight: FontWeight.w700)),
            Text('${h.draws} Hòa', style: const TextStyle(color: _amber, fontSize: 11, fontWeight: FontWeight.w700)),
            Text('${h.losses} Thua', style: const TextStyle(color: _red, fontSize: 11, fontWeight: FontWeight.w700)),
          ],
        ),
        if (total < h.played)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${h.played - total} trận chưa ghi tỉ số không tính vào thắng/hòa/thua',
              style: const TextStyle(color: _muted, fontSize: 10),
            ),
          ),
      ],
    );
  }

  Widget _stat(String value, String label, Color color) => Column(
        children: [
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 17)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      );

  Widget _matchRow(MatchJournal m) {
    final result = m.result;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: resultColor(result), width: 3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [
                    m.dateLabel,
                    if (m.isHome != null) m.isHome! ? 'Sân nhà' : 'Sân khách',
                    if ((m.position ?? '').isNotEmpty) m.position!,
                  ].join(' • '),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                ),
                const SizedBox(height: 3),
                Text(
                  '${'★' * m.rating}${'☆' * (5 - m.rating)}  ${m.goals} bàn • ${m.assists} kiến tạo',
                  style: const TextStyle(color: _amber, fontSize: 11),
                ),
              ],
            ),
          ),
          if (m.scoreLabel != null)
            Text(
              m.scoreLabel!,
              style: TextStyle(color: resultColor(result), fontWeight: FontWeight.w900, fontSize: 18),
            ),
        ],
      ),
    );
  }
}
