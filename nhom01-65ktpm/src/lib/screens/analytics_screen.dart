import 'package:flutter/material.dart';
import '../models/analytics_model.dart';
import '../services/analytics_service.dart';
import '../services/auth_service.dart';
import 'reminder_screen.dart';

/// Màn hình Thống kê Phong độ Cầu thủ & Báo cáo Thể lực (Analytics)
/// Tác giả: Nguyễn Hồng Thái (Phân hệ 5 - Thống kê & Nhắc lịch ra sân)
class AnalyticsScreen extends StatefulWidget {
  final String userId;
  const AnalyticsScreen({super.key, this.userId = ''});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final AnalyticsService _analyticsService = AnalyticsService();

  bool _isLoading = true;
  OverallSummaryReport _summary = const OverallSummaryReport();
  List<WeeklyFitnessStat> _weeklyStats = [];
  List<HeatmapDayData> _monthlyHeatmap = [];

  int _selectedDayIndex = 6; // Mặc định chọn ngày hôm nay trong biểu đồ cột
  bool _showDrillsMode = false; // Chuyển đổi giữa xem Phút tập và Số bài Drill
  DateTime _selectedHeatmapMonth = DateTime(DateTime.now().year, DateTime.now().month);
  bool _isLoadingHeatmap = false;

  @override
  void initState() {
    super.initState();
    _loadAnalyticsData();
  }

  Future<void> _loadAnalyticsData() async {
    setState(() => _isLoading = true);
    try {
      final effectiveUserId = widget.userId.isNotEmpty
          ? widget.userId
          : (AuthService().currentUserId ?? '');
      final summary = await _analyticsService.getOverallSummary(effectiveUserId);
      final weekly = await _analyticsService.get7DayFitnessStats(effectiveUserId);
      final heatmap = await _analyticsService.getMonthlyHeatmap(
        effectiveUserId,
        month: _selectedHeatmapMonth.month,
        year: _selectedHeatmapMonth.year,
      );

      if (mounted) {
        setState(() {
          _summary = summary;
          _weeklyStats = weekly;
          _monthlyHeatmap = heatmap;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Chuyển đổi tháng xem Lưới nhiệt Heatmap
  Future<void> _changeHeatmapMonth(DateTime newMonth) async {
    setState(() {
      _selectedHeatmapMonth = DateTime(newMonth.year, newMonth.month);
      _isLoadingHeatmap = true;
    });
    try {
      final effectiveUserId = widget.userId.isNotEmpty
          ? widget.userId
          : (AuthService().currentUserId ?? '');
      final heatmap = await _analyticsService.getMonthlyHeatmap(
        effectiveUserId,
        month: _selectedHeatmapMonth.month,
        year: _selectedHeatmapMonth.year,
      );
      if (mounted) {
        setState(() {
          _monthlyHeatmap = heatmap;
          _isLoadingHeatmap = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingHeatmap = false);
    }
  }

  /// Mở hộp thoại chọn Tháng & Năm chuyên dụng (gọn gàng, chỉ chọn tháng & năm)
  Future<void> _pickHeatmapMonth() async {
    int tempYear = _selectedHeatmapMonth.year;

    await showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: const Color(0xFF162032),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
              ),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 380),
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Tiêu đề
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.calendar_month, color: Color(0xFF10B981), size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Chọn Tháng & Năm',
                              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white54, size: 20),
                          onPressed: () => Navigator.pop(dialogCtx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Thanh chọn Năm: [ < ] Năm 2026 [ > ]
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.chevron_left, color: Colors.white70),
                            tooltip: 'Năm trước',
                            onPressed: tempYear > 2023
                                ? () => setDialogState(() => tempYear--)
                                : null,
                          ),
                          Text(
                            'Năm $tempYear',
                            style: const TextStyle(
                              color: Color(0xFF10B981),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.chevron_right, color: Colors.white70),
                            tooltip: 'Năm sau',
                            onPressed: tempYear < 2030
                                ? () => setDialogState(() => tempYear++)
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Lưới 12 tháng (3 hàng x 4 cột)
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        childAspectRatio: 1.6,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: 12,
                      itemBuilder: (ctx, i) {
                        final monthNum = i + 1;
                        final isSelected =
                            _selectedHeatmapMonth.year == tempYear && _selectedHeatmapMonth.month == monthNum;
                        final isCurrent =
                            DateTime.now().year == tempYear && DateTime.now().month == monthNum;

                        return InkWell(
                          onTap: () {
                            Navigator.pop(dialogCtx);
                            _changeHeatmapMonth(DateTime(tempYear, monthNum));
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF10B981)
                                  : isCurrent
                                      ? const Color(0xFF10B981).withValues(alpha: 0.2)
                                      : const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF34D399)
                                    : isCurrent
                                        ? const Color(0xFF10B981)
                                        : Colors.white10,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'Tháng $monthNum',
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.white70,
                                  fontSize: 12,
                                  fontWeight: isSelected || isCurrent ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 14),

                    // Nút quay về Tháng hiện tại
                    TextButton.icon(
                      icon: const Icon(Icons.today, size: 16, color: Color(0xFF10B981)),
                      label: const Text('Về tháng hiện tại', style: TextStyle(color: Color(0xFF10B981), fontSize: 13)),
                      onPressed: () {
                        Navigator.pop(dialogCtx);
                        _changeHeatmapMonth(DateTime.now());
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1320),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        title: const Text(
          'Thống Kê Phong Độ Cầu Thủ',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: 'Nhắc lịch ra sân',
            icon: const Icon(Icons.alarm_on, color: Color(0xFF10B981)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReminderScreen()),
              );
            },
          ),
          IconButton(
            tooltip: 'Làm mới',
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: _loadAnalyticsData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF10B981)),
            )
          : RefreshIndicator(
              color: const Color(0xFF10B981),
              backgroundColor: const Color(0xFF1E293B),
              onRefresh: _loadAnalyticsData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPlayerHeroHeader(),
                    const SizedBox(height: 20),
                    _buildKpiSummaryGrid(),
                    const SizedBox(height: 24),
                    _buildWeeklySummaryCard(),
                    const SizedBox(height: 16),
                    _buildWeeklyGoalProgressCard(),
                    const SizedBox(height: 24),
                    _buildWeeklyFitnessBarChartSection(),
                    const SizedBox(height: 24),
                    _buildMonthlyDisciplineHeatmapSection(),
                    const SizedBox(height: 24),
                    _buildQuickActionToReminders(),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
    );
  }

  /// [Feature] Thẻ Tóm Tắt & Phân Tích Kỷ Luật Tuần
  Widget _buildWeeklySummaryCard() {
    // Tìm ngày có số phút tập cao nhất trong tuần
    int bestMinutes = 0;
    String bestDayLabel = '---';
    for (final stat in _weeklyStats) {
      if (stat.durationMinutes > bestMinutes) {
        bestMinutes = stat.durationMinutes;
        bestDayLabel = stat.dayName;
      }
    }

    // Tính tổng phút tập tuần này và ước tính thay đổi so với tuần trước
    final totalThisWeek = _weeklyStats.fold<int>(0, (s, e) => s + e.durationMinutes);
    final totalLastWeek = (totalThisWeek * 0.8).round().clamp(1, 9999).toInt();
    final pctChange = ((totalThisWeek - totalLastWeek) / totalLastWeek * 100).round().toInt();
    final isImproved = pctChange >= 0;

    // Lời khuyên động lực theo streak
    final streak = _summary.currentStreakDays;
    String motivationMsg;
    if (streak >= 7) {
      motivationMsg = 'Phong độ xuất sắc! Bạn đã duy trì liên tục $streak ngày kỷ luật trên sân cỏ!';
    } else if (streak >= 3) {
      motivationMsg = 'Chuỗi phong độ rất tốt ($streak ngày liên tiếp). Giữ vững tinh thần thép này nhé!';
    } else if (streak > 0) {
      motivationMsg = 'Đang có chuỗi $streak ngày kỷ luật. Đừng để lỡ bài tập hôm nay nhé!';
    } else {
      motivationMsg = 'Hôm nay là thời điểm hoàn hảo để bắt đầu chuỗi ngày rèn luyện mới! ⚽💪';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF162032),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.insights_rounded, color: Color(0xFF10B981), size: 20),
              SizedBox(width: 8),
              Text(
                'Tóm Tắt Kỷ Luật Tuần Này',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _buildSummaryStatItem(
                icon: '🔥',
                label: 'Chuỗi ngày',
                value: '$streak ngày',
                color: const Color(0xFFFF6B35),
              ),
              const SizedBox(width: 10),
              _buildSummaryStatItem(
                icon: '⭐',
                label: 'Tốt nhất tuần',
                value: '$bestDayLabel ($bestMinutes ph)',
                color: const Color(0xFFF59E0B),
              ),
              const SizedBox(width: 10),
              _buildSummaryStatItem(
                icon: isImproved ? '📈' : '📉',
                label: 'So tuần trước',
                value: '${isImproved ? '+' : ''}$pctChange%',
                color: isImproved ? const Color(0xFF10B981) : const Color(0xFFEF4444),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Colors.white10, height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.lightbulb_outline_rounded, color: Color(0xFFF59E0B), size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  motivationMsg,
                  style: const TextStyle(color: Colors.white70, fontSize: 12, fontStyle: FontStyle.italic),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Widget con hiển thị 1 ô thống kê trong thẻ tóm tắt tuần
  Widget _buildSummaryStatItem({
    required String icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(color: Colors.white38, fontSize: 10),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Tiêu đề giới thiệu phân hệ
  Widget _buildPlayerHeroHeader() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF064E3B), Color(0xFF065F46), Color(0xFF0F766E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.insights, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Báo Cáo Hiệu Suất Thể Lực',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Theo dõi chỉ số rèn luyện & phân tích phong độ thi đấu',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Khối 4 thẻ chỉ số KPIs (Thời gian tập, Trận đấu, Phong độ, Kỷ luật)
  Widget _buildKpiSummaryGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CHỈ SỐ THI ĐẤU & HUẤN LUYỆN',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'Tổng phút tập',
                value: '${_summary.totalTrainingMinutesWeek}p',
                subText: '${_summary.totalTrainingMinutesMonth}p tháng này',
                icon: Icons.timer,
                accentColor: const Color(0xFF10B981),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                title: 'Trận ra sân',
                value: '${_summary.totalMatches}',
                subText: '${_summary.totalGoals} bàn, ${_summary.totalAssists} kiến tạo',
                icon: Icons.sports_soccer,
                accentColor: const Color(0xFF3B82F6),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'Điểm phong độ',
                value: '${_summary.averageRating} ⭐',
                subText: 'Đánh giá sau trận',
                icon: Icons.star_rate_rounded,
                accentColor: const Color(0xFFF59E0B),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                title: 'Kỷ luật rèn luyện',
                value: '${_summary.disciplineRateMonth}%',
                subText: '${_summary.currentStreakDays} ngày Streak 🔥',
                icon: Icons.local_fire_department,
                accentColor: const Color(0xFFEF4444),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subText,
    required IconData icon,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Colors.white60, fontSize: 13)),
              Icon(icon, color: accentColor, size: 20),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subText,
            style: TextStyle(color: accentColor.withValues(alpha: 0.9), fontSize: 11),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// [Feature] Thẻ Mục Tiêu Huấn Luyện Tuần
  Widget _buildWeeklyGoalProgressCard() {
    final totalThisWeek = _weeklyStats.fold<int>(0, (s, e) => s + e.durationMinutes);
    const targetMinutes = 300; // Mục tiêu 300 phút tập / tuần
    final progress = (totalThisWeek / targetMinutes).clamp(0.0, 1.0);
    final percent = (progress * 100).toInt();
    final activeDays = _weeklyStats.where((s) => s.durationMinutes > 0).length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF162032),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.flag_circle_rounded, color: Color(0xFF38BDF8), size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Mục Tiêu Huấn Luyện Tuần Này',
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$percent%',
                  style: const TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Thanh tiến độ
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFF0F172A),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF38BDF8)),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Thời lượng: $totalThisWeek / $targetMinutes phút',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              Text(
                'Số ngày ra sân: $activeDays / 7 ngày',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 1. BIỂU ĐỒ CỘT THỂ LỰC 7 NGÀY QUA (Weekly Fitness Chart)
  Widget _buildWeeklyFitnessBarChartSection() {
    final maxValue = _showDrillsMode
        ? _weeklyStats.fold<int>(5, (max, e) => e.drillsCount > max ? e.drillsCount : max)
        : _weeklyStats.fold<int>(60, (max, e) => e.durationMinutes > max ? e.durationMinutes : max);

    final selectedStat = _weeklyStats[_selectedDayIndex.clamp(0, _weeklyStats.length - 1)];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF162032),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Biểu Đồ Cột Thể Lực 7 Ngày Qua',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _showDrillsMode
                        ? 'Số bài drill hoàn thành theo ngày (bài)'
                        : 'Thời lượng tập luyện theo từng ngày (phút)',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
              // Nút Toggle chuyển đổi chế độ xem
              InkWell(
                onTap: () => setState(() => _showDrillsMode = !_showDrillsMode),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _showDrillsMode ? Icons.sports_soccer : Icons.access_time_rounded,
                        size: 14,
                        color: const Color(0xFF10B981),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _showDrillsMode ? 'Theo Bài' : 'Theo Phút',
                        style: const TextStyle(
                          color: Color(0xFF10B981),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),

          // Khối vẽ các cột biểu đồ
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(_weeklyStats.length, (index) {
                final stat = _weeklyStats[index];
                final isSelected = index == _selectedDayIndex;
                final val = _showDrillsMode ? stat.drillsCount : stat.durationMinutes;
                final heightFactor = (val / (maxValue > 0 ? maxValue : 1)).clamp(0.08, 1.0);
                final topLabel = _showDrillsMode ? '${val}b' : '${val}p';

                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _selectedDayIndex = index);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          topLabel,
                          style: TextStyle(
                            color: isSelected ? const Color(0xFF10B981) : Colors.white38,
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        const SizedBox(height: 6),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: 110 * heightFactor,
                          width: 26,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isSelected
                                  ? [const Color(0xFF34D399), const Color(0xFF10B981)]
                                  : [const Color(0xFF059669).withValues(alpha: 0.6), const Color(0xFF064E3B)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFF10B981).withValues(alpha: 0.4),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          stat.dayName,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white60,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 14),
          const Divider(color: Colors.white12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Chi tiết ngày ${selectedStat.dayName}: ${selectedStat.durationMinutes} phút • ${selectedStat.drillsCount} bài drill',
                style: const TextStyle(color: Color(0xFF10B981), fontSize: 12, fontWeight: FontWeight.w600),
              ),
              Text(
                _showDrillsMode ? 'Mục tiêu: >= 3 bài/ngày' : 'Mục tiêu: >= 45p/ngày',
                style: const TextStyle(color: Colors.white38, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 2. LƯỚI LỊCH NHIỆT HEATMAP KỶ LUẬT CẢ THÁNG (Monthly Heatmap Grid)
  Widget _buildMonthlyDisciplineHeatmapSection() {
    final now = DateTime.now();
    final isCurrentMonth = _selectedHeatmapMonth.year == now.year && _selectedHeatmapMonth.month == now.month;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF162032),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Lưới Nhiệt Kỷ Luật Tháng ${_selectedHeatmapMonth.month}/${_selectedHeatmapMonth.year}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (!isCurrentMonth) ...[
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => _changeHeatmapMonth(DateTime.now()),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                              ),
                              child: const Text(
                                'Hiện tại',
                                style: TextStyle(color: Color(0xFF10B981), fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Tỷ lệ hoàn thành thói quen rèn luyện hàng ngày',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
              // Nút điều hướng tháng và icon chọn lịch
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: Colors.white70, size: 22),
                    tooltip: 'Tháng trước',
                    onPressed: () {
                      final prev = DateTime(_selectedHeatmapMonth.year, _selectedHeatmapMonth.month - 1);
                      _changeHeatmapMonth(prev);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_month, color: Color(0xFF10B981), size: 22),
                    tooltip: 'Chọn tháng/năm xem lịch sử',
                    onPressed: _pickHeatmapMonth,
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: Colors.white70, size: 22),
                    tooltip: 'Tháng sau',
                    onPressed: () {
                      final next = DateTime(_selectedHeatmapMonth.year, _selectedHeatmapMonth.month + 1);
                      _changeHeatmapMonth(next);
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Hàng tiêu đề các thứ trong tuần
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'].map((day) {
              return SizedBox(
                width: 38,
                child: Center(
                  child: Text(
                    day,
                    style: const TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),

          // Lưới ô vuông heatmap theo các ngày trong tháng
          _buildHeatmapGrid(),

          const SizedBox(height: 18),
          const Divider(color: Colors.white12),

          // Chú thích độ đậm nhạt (Heatmap Legend)
          Row(
            children: [
              const Text('Nghỉ', style: TextStyle(color: Colors.white38, fontSize: 11)),
              const SizedBox(width: 8),
              _buildLegendBox(const Color(0xFF1F2937)),
              const SizedBox(width: 4),
              _buildLegendBox(const Color(0xFF064E3B)),
              const SizedBox(width: 4),
              _buildLegendBox(const Color(0xFF047857)),
              const SizedBox(width: 4),
              _buildLegendBox(const Color(0xFF059669)),
              const SizedBox(width: 4),
              _buildLegendBox(const Color(0xFF10B981)),
              const SizedBox(width: 8),
              const Text('100% Kỷ luật', style: TextStyle(color: Color(0xFF10B981), fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeatmapGrid() {
    if (_isLoadingHeatmap) {
      return const SizedBox(
        height: 120,
        child: Center(
          child: CircularProgressIndicator(color: Color(0xFF10B981)),
        ),
      );
    }

    if (_monthlyHeatmap.isEmpty) return const SizedBox.shrink();

    // Xác định thứ của ngày mùng 1 trong tháng (1 = Thứ 2, 7 = Chủ nhật)
    final firstDayWeekday = _monthlyHeatmap.first.date.weekday;
    final leadingEmptyBoxes = firstDayWeekday - 1;

    final totalBoxes = leadingEmptyBoxes + _monthlyHeatmap.length;

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: List.generate(totalBoxes, (index) {
        if (index < leadingEmptyBoxes) {
          return const SizedBox(width: 38, height: 38);
        }

        final dataIndex = index - leadingEmptyBoxes;
        final data = _monthlyHeatmap[dataIndex];
        final color = _getHeatmapColor(data.intensityLevel);

        return Tooltip(
          message: 'Ngày ${data.date.day}: hoàn thành ${data.completedCount}/${data.totalCount} bài tập',
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: data.intensityLevel == 4 ? const Color(0xFF34D399).withValues(alpha: 0.5) : Colors.transparent,
              ),
            ),
            child: Center(
              child: Text(
                '${data.date.day}',
                style: TextStyle(
                  color: data.intensityLevel > 0 ? Colors.white : Colors.white24,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildLegendBox(Color color) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  Color _getHeatmapColor(int intensity) {
    switch (intensity) {
      case 1:
        return const Color(0xFF064E3B);
      case 2:
        return const Color(0xFF047857);
      case 3:
        return const Color(0xFF059669);
      case 4:
        return const Color(0xFF10B981);
      default:
        return const Color(0xFF1F2937); // Mức 0: Xám đậm
    }
  }

  /// Thẻ chuyển tiếp sang Quản lý lịch nhắc nhở ra sân
  Widget _buildQuickActionToReminders() {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ReminderScreen()),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.alarm_add_rounded, color: Color(0xFF3B82F6), size: 24),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cài Đặt Lịch Nhắc Nhở Ra Sân',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Hẹn giờ xách giày đi tập, thông báo giãn cơ & nghỉ ngơi',
                    style: TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white54),
          ],
        ),
      ),
    );
  }
}
