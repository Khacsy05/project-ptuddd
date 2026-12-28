import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/habit_model.dart';
import '../models/player_profile_model.dart';
import '../services/habit_service.dart';

class _RankInfo {
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final int nextTargetDays;

  const _RankInfo({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.nextTargetDays,
  });
}

_RankInfo _getRankForStreak(int streakDays) {
  if (streakDays >= 30) {
    return const _RankInfo(
      title: 'HUYỀN THOẠI KỶ LUẬT',
      subtitle: 'Đẳng cấp chuyên nghiệp tối thượng',
      color: Color(0xFFA855F7),
      icon: Icons.workspace_premium,
      nextTargetDays: 30,
    );
  }
  if (streakDays >= 14) {
    return const _RankInfo(
      title: 'ĐỘI TRƯỞNG BẢN LĨNH',
      subtitle: 'Hình mẫu kỷ luật trên sân cỏ',
      color: Color(0xFFF59E0B),
      icon: Icons.military_tech,
      nextTargetDays: 30,
    );
  }
  if (streakDays >= 7) {
    return const _RankInfo(
      title: 'CHIẾN BINH SÂN CỎ',
      subtitle: 'Duy trì phong độ cực kỳ ổn định',
      color: Color(0xFF10B981),
      icon: Icons.shield,
      nextTargetDays: 14,
    );
  }
  if (streakDays >= 3) {
    return const _RankInfo(
      title: 'CẦU THỦ KỶ LUẬT',
      subtitle: 'Đang xây dựng nền tảng vững chắc',
      color: Color(0xFF38BDF8),
      icon: Icons.bolt,
      nextTargetDays: 7,
    );
  }
  return const _RankInfo(
    title: 'TÂN BINH SÂN CỎ',
    subtitle: 'Bắt đầu hành trình rèn luyện',
    color: Color(0xFF94A3B8),
    icon: Icons.sports_soccer,
    nextTargetDays: 3,
  );
}

class _BadgeItem {
  final String title;
  final String condition;
  final IconData icon;
  final Color color;
  final bool unlocked;

  const _BadgeItem({
    required this.title,
    required this.condition,
    required this.icon,
    required this.color,
    required this.unlocked,
  });
}

/// Hiển thị Bottom Sheet Hệ thống Huy hiệu & Cấp bậc Kỷ luật
void showBallerAchievementsSheet(
  BuildContext context, {
  required int streakDays,
  required List<HabitModel> habits,
}) {
  final rank = _getRankForStreak(streakDays);
  final completedCount = habits.where((h) => h.isCompletedToday).length;
  final totalCount = habits.length;

  final techHabits =
      habits.where((h) => h.category == HabitCategory.technical).toList();
  final allTechDone =
      techHabits.isNotEmpty && techHabits.every((h) => h.isCompletedToday);

  final badges = [
    _BadgeItem(
      title: 'Khởi Động Sân Cỏ',
      condition: 'Hoàn thành ít nhất 1 bài tập hôm nay',
      icon: Icons.directions_run,
      color: const Color(0xFF38BDF8),
      unlocked: completedCount >= 1,
    ),
    _BadgeItem(
      title: 'Hat-trick Kỷ Luật',
      condition: 'Đạt chuỗi Streak từ 3 ngày liên tục',
      icon: Icons.local_fire_department,
      color: const Color(0xFFF59E0B),
      unlocked: streakDays >= 3,
    ),
    _BadgeItem(
      title: 'Chiến Binh 7 Ngày',
      condition: 'Đạt chuỗi Streak từ 7 ngày liên tục',
      icon: Icons.shield,
      color: const Color(0xFF10B981),
      unlocked: streakDays >= 7,
    ),
    _BadgeItem(
      title: 'Cỗ Máy Hoàn Hảo',
      condition: 'Hoàn thành 100% bài tập trong ngày',
      icon: Icons.verified,
      color: const Color(0xFF22C55E),
      unlocked: totalCount > 0 && completedCount == totalCount,
    ),
    _BadgeItem(
      title: 'Bậc Thầy Kỹ Thuật',
      condition: 'Hoàn thành toàn bộ bài Kỹ thuật hôm nay',
      icon: Icons.sports_soccer,
      color: const Color(0xFF6366F1),
      unlocked: allTechDone,
    ),
    _BadgeItem(
      title: 'Đội Trưởng 14 Ngày',
      condition: 'Duy trì chuỗi Streak từ 14 ngày trở lên',
      icon: Icons.emoji_events,
      color: const Color(0xFFA855F7),
      unlocked: streakDays >= 14,
    ),
  ];

  final unlockedCount = badges.where((b) => b.unlocked).length;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF131C2E),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      side: BorderSide(color: Color(0xFF283856), width: 1.5),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      expand: false,
      builder: (_, scrollController) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF334155),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.emoji_events,
                        color: Color(0xFFF59E0B), size: 22),
                    SizedBox(width: 8),
                    Text(
                      'HUY HIỆU & CẤP BẬC',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFF8FAFC),
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0E17),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: const Color(0xFF10B981).withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    '$unlockedCount/${badges.length} Đã mở',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF10B981),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Card Cấp bậc hiện tại
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    rank.color.withValues(alpha: 0.18),
                    const Color(0xFF0A0E17),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: rank.color.withValues(alpha: 0.6)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: rank.color.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: rank.color, width: 1.5),
                    ),
                    child: Icon(rank.icon, color: rank.color, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rank.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: rank.color,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          rank.subtitle,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          streakDays >= 30
                              ? 'Đã đạt cấp bậc cao nhất!'
                              : 'Còn ${rank.nextTargetDays - streakDays} ngày nữa để lên hạng tiếp theo',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFF8FAFC),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Danh sách huy hiệu
            Expanded(
              child: ListView.separated(
                controller: scrollController,
                itemCount: badges.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final b = badges[index];
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: b.unlocked
                          ? const Color(0xFF18243A)
                          : const Color(0xFF0D131F),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: b.unlocked
                            ? b.color.withValues(alpha: 0.7)
                            : const Color(0xFF1E293B),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: b.unlocked
                                ? b.color.withValues(alpha: 0.18)
                                : const Color(0xFF131D2E),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            b.unlocked ? b.icon : Icons.lock_outline,
                            color: b.unlocked
                                ? b.color
                                : const Color(0xFF475569),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                b.title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: b.unlocked
                                      ? const Color(0xFFF8FAFC)
                                      : const Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                b.condition,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (b.unlocked)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: b.color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'ĐẠT ĐƯỢC',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: b.color,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Hiển thị Dialog Thẻ Thành Tích Cầu Thủ (Baller Card Summary)
void showBallerSummaryCardDialog(
  BuildContext context, {
  required PlayerProfileModel? profile,
  required int streakDays,
  required List<HabitModel> habits,
  required DateTime selectedDate,
}) {
  final rank = _getRankForStreak(streakDays);
  final completedHabits = habits.where((h) => h.isCompletedToday).toList();
  final totalCount = habits.length;
  final completedCount = completedHabits.length;
  final percent =
      totalCount == 0 ? 0 : ((completedCount / totalCount) * 100).round();

  // Tính chỉ số OVR (Overall Rating kiểu thẻ cầu thủ: 70 -> 99)
  final ovr = (70 + (percent * 0.2).round() + streakDays.clamp(0, 9)).clamp(70, 99);

  final playerName =
      (profile?.fullName.isNotEmpty ?? false) ? profile!.fullName : 'Cầu Thủ';
  final position = profile?.position ?? 'Tiền đạo';
  final jersey = profile?.jerseyNumber ?? 10;
  final club = profile?.clubTeam ?? 'FC 65KTPM';
  final dateStr =
      '${selectedDate.day.toString().padLeft(2, '0')}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.year}';

  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 380),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0F192B), Color(0xFF090D16)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF10B981), width: 2),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF10B981).withValues(alpha: 0.28),
              blurRadius: 24,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header thẻ cầu thủ: OVR + Vị trí + CLB
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$ovr',
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF10B981),
                          height: 1.0,
                        ),
                      ),
                      Text(
                        'OVR • #$jersey',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF38BDF8),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF334155)),
                        ),
                        child: Text(
                          club.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFF8FAFC),
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateStr,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Avatar + Tên + Rank
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF10B981), Color(0xFF38BDF8)],
                  ),
                ),
                child: CircleAvatar(
                  radius: 38,
                  backgroundColor: const Color(0xFF0A0E17),
                  backgroundImage: (profile?.avatarUrl != null &&
                          profile!.avatarUrl!.isNotEmpty)
                      ? NetworkImage(profile.avatarUrl!)
                      : null,
                  child: (profile?.avatarUrl == null ||
                          profile!.avatarUrl!.isEmpty)
                      ? const Icon(Icons.sports_soccer,
                          color: Color(0xFF10B981), size: 36)
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                playerName.toUpperCase(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFF8FAFC),
                  letterSpacing: 0.8,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                '$position • ${rank.title}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: rank.color,
                ),
              ),

              const SizedBox(height: 14),

              // 3 Chỉ số chính
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF131D2E),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF283856)),
                ),
                child: Row(
                  children: [
                    _buildCardStat('STREAK', '$streakDays ngày',
                        const Color(0xFFF59E0B)),
                    Container(
                        width: 1, height: 28, color: const Color(0xFF283856)),
                    _buildCardStat(
                        'TIẾN ĐỘ', '$percent%', const Color(0xFF10B981)),
                    Container(
                        width: 1, height: 28, color: const Color(0xFF283856)),
                    _buildCardStat('HOÀN THÀNH', '$completedCount/$totalCount',
                        const Color(0xFF38BDF8)),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Danh sách bài đã xong
              if (completedHabits.isNotEmpty) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'ĐÃ CHINH PHỤC HÔM NAY:',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF94A3B8).withValues(alpha: 0.9),
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ...completedHabits.take(3).map(
                          (h) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: const Color(0xFF10B981)
                                      .withValues(alpha: 0.4)),
                            ),
                            child: Text(
                              '✓ ${h.title}',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFF8FAFC),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                    if (completedHabits.length > 3)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '+${completedHabits.length - 3} bài khác',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF38BDF8),
                          ),
                        ),
                      ),
                  ],
                ),
              ] else
                const Text(
                  'Hãy check-in bài tập đầu tiên để lấp đầy thẻ thành tích!',
                  style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                  textAlign: TextAlign.center,
                ),

              const SizedBox(height: 16),

              // Nút hành động
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF94A3B8),
                        side: const BorderSide(color: Color(0xFF334155)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Đóng',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        final shareText = '⚽ BALLER DISCIPLINE ($dateStr)\n'
                            '👤 $playerName (#$jersey - $position)\n'
                            '🏆 Cấp bậc: ${rank.title} (OVR $ovr)\n'
                            '🔥 Chuỗi Kỷ luật: $streakDays ngày\n'
                            '✅ Hoàn thành hôm nay: $completedCount/$totalCount bài ($percent%)';
                        Clipboard.setData(ClipboardData(text: shareText));
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Đã sao chép Thẻ Thành Tích để chia sẻ với đồng đội!'),
                            backgroundColor: Color(0xFF059669),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded, size: 16),
                      label: const Text('Sao chép thẻ',
                          style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _buildCardStat(String label, String value, Color color) {
  return Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: Color(0xFF94A3B8),
            letterSpacing: 0.5,
          ),
        ),
      ],
    ),
  );
}

/// Hiển thị Bottom Sheet Lịch Kỷ Luật Đầy Đủ Cả Tháng (Full Month Calendar)
void showFullMonthCalendarModal(
  BuildContext context, {
  required DateTime selectedDate,
  required String? userId,
  required HabitService habitService,
  required ValueChanged<DateTime> onSelectDate,
}) {
  DateTime focusedMonth = DateTime(selectedDate.year, selectedDate.month);
  Set<String> completedDates = {};
  bool isLoadingMonth = true;
  bool initialized = false;

  String formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> loadMonth(
      DateTime month, void Function(void Function()) setModalState) async {
    setModalState(() => isLoadingMonth = true);
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    Set<String> dates = {};
    if (userId != null && userId.isNotEmpty) {
      dates =
          await habitService.getCompletedDatesInWeek(userId, firstDay, lastDay);
    }
    setModalState(() {
      completedDates = dates;
      isLoadingMonth = false;
    });
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF131C2E),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      side: BorderSide(color: Color(0xFF283856), width: 1.5),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (context, setModalState) {
        if (!initialized) {
          initialized = true;
          Future.microtask(() => loadMonth(focusedMonth, setModalState));
        }

        final now = DateTime.now();
        final firstDayOfMonth =
            DateTime(focusedMonth.year, focusedMonth.month, 1);
        final daysInMonth =
            DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
        // weekday: 1 (Mon) -> 7 (Sun), leading empty slots = weekday - 1
        final leadingEmpty = firstDayOfMonth.weekday - 1;
        final totalCells = leadingEmpty + daysInMonth;
        final dayNames = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF334155),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 14),

              // Header điều hướng tháng
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () {
                      focusedMonth =
                          DateTime(focusedMonth.year, focusedMonth.month - 1);
                      loadMonth(focusedMonth, setModalState);
                    },
                    icon: const Icon(Icons.chevron_left_rounded,
                        color: Color(0xFFF8FAFC), size: 26),
                  ),
                  Column(
                    children: [
                      Text(
                        'THÁNG ${focusedMonth.month.toString().padLeft(2, '0')} / ${focusedMonth.year}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFF8FAFC),
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isLoadingMonth
                            ? 'Đang tải dữ liệu...'
                            : '${completedDates.length} ngày có bài tập hoàn thành',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF10B981),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () {
                      focusedMonth =
                          DateTime(focusedMonth.year, focusedMonth.month + 1);
                      loadMonth(focusedMonth, setModalState);
                    },
                    icon: const Icon(Icons.chevron_right_rounded,
                        color: Color(0xFFF8FAFC), size: 26),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Tên các thứ
              Row(
                children: dayNames
                    .map(
                      (d) => Expanded(
                        child: Center(
                          child: Text(
                            d,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),

              // Lưới các ngày trong tháng
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  childAspectRatio: 1.0,
                ),
                itemCount: totalCells,
                itemBuilder: (context, index) {
                  if (index < leadingEmpty) {
                    return const SizedBox.shrink();
                  }
                  final dayNumber = index - leadingEmpty + 1;
                  final date = DateTime(
                      focusedMonth.year, focusedMonth.month, dayNumber);
                  final dateStr = formatDate(date);
                  final isSelected = date.year == selectedDate.year &&
                      date.month == selectedDate.month &&
                      date.day == selectedDate.day;
                  final isToday = date.year == now.year &&
                      date.month == now.month &&
                      date.day == now.day;
                  final hasCompleted = completedDates.contains(dateStr);

                  return InkWell(
                    onTap: () {
                      Navigator.pop(ctx);
                      onSelectDate(date);
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? const LinearGradient(
                                colors: [Color(0xFF10B981), Color(0xFF059669)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: isSelected
                            ? null
                            : (isToday
                                ? const Color(0xFF1E293B)
                                : const Color(0xFF0A0E17)),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF10B981)
                              : (isToday
                                  ? const Color(0xFF38BDF8)
                                  : const Color(0xFF1E293B)),
                          width: isToday || isSelected ? 1.4 : 1.0,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$dayNumber',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: isSelected
                                  ? Colors.black
                                  : (isToday
                                      ? const Color(0xFF38BDF8)
                                      : const Color(0xFFF8FAFC)),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: hasCompleted
                                  ? (isSelected
                                      ? Colors.black
                                      : const Color(0xFF10B981))
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),

              // Chú thích & Nút Về hôm nay
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.circle, color: Color(0xFF10B981), size: 8),
                      SizedBox(width: 6),
                      Text(
                        'Ngày đã hoàn thành bài tập',
                        style:
                            TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () {
                      final today = DateTime(now.year, now.month, now.day);
                      Navigator.pop(ctx);
                      onSelectDate(today);
                    },
                    icon: const Icon(Icons.today_rounded,
                        size: 16, color: Color(0xFF10B981)),
                    label: const Text(
                      'Hôm nay',
                      style: TextStyle(
                        color: Color(0xFF10B981),
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
}
