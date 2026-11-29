import 'package:flutter/material.dart';
import '../models/drill_session.dart';
import '../services/drill_cloud_service.dart';

class DrillHistoryScreen extends StatefulWidget {
  const DrillHistoryScreen({super.key});

  @override
  State<DrillHistoryScreen> createState() => _DrillHistoryScreenState();
}

class _DrillHistoryScreenState extends State<DrillHistoryScreen> {
  final DrillCloudService _cloudService = DrillCloudService();
  List<DrillSession> _sessions = [];
  bool _isLoading = true;
  String _dateFilter = 'Mọi lúc';

  static const List<String> _dateFilters = ['Mọi lúc', '7 ngày', '30 ngày'];

  List<DrillSession> get _filteredSessions {
    if (_dateFilter == 'Mọi lúc') return _sessions;
    final days = _dateFilter == '7 ngày' ? 7 : 30;
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return _sessions.where((s) => s.createdAt.isAfter(cutoff)).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final data = await _cloudService.fetchSessions();
      if (!mounted) return;
      setState(() {
        _sessions = data;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể tải lịch sử: ${e.toString()}'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deleteSession(DrillSession session) async {
    if (session.id == null) return;
    try {
      await _cloudService.deleteSession(session.id!);
      if (!mounted) return;
      setState(() {
        _sessions.removeWhere((item) => item.id == session.id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã xóa phiên tập khỏi lịch sử.'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể xóa: ${e.toString()}'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  int get _totalMinutes => _filteredSessions.fold<int>(
      0, (sum, item) => sum + item.durationMinutes);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF131C2E),
        foregroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFFF8FAFC),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'LỊCH SỬ TẬP LUYỆN',
          style: TextStyle(
            color: Color(0xFFF8FAFC),
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF10B981)),
            )
          : RefreshIndicator(
              color: const Color(0xFF10B981),
              backgroundColor: const Color(0xFF131D2E),
              onRefresh: _loadSessions,
              child: _sessions.isEmpty
                  ? _buildEmptyState()
                  : Column(
                      children: [
                        _buildSummaryHeader(_filteredSessions.length),
                        _buildDateFilterBar(),
                        Expanded(
                          child: _filteredSessions.isEmpty
                              ? const Center(
                                  child: Text(
                                    'Không có phiên tập trong khoảng thời gian này',
                                    style: TextStyle(
                                      color: Color(0xFF94A3B8),
                                      fontSize: 14,
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 4, 16, 24),
                                  itemCount: _filteredSessions.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final session = _filteredSessions[index];
                                    return _buildSessionCard(session);
                                  },
                                ),
                        ),
                      ],
                    ),
            ),
    );
  }

  Widget _buildDateFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: _dateFilters.map((filter) {
          final isSelected = filter == _dateFilter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (_) => setState(() => _dateFilter = filter),
              backgroundColor: const Color(0xFF131D2E),
              selectedColor: const Color(0xFF10B981),
              labelStyle: TextStyle(
                color: isSelected
                    ? const Color(0xFF000000)
                    : const Color(0xFFF8FAFC),
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
              side: BorderSide(
                color: isSelected
                    ? const Color(0xFF10B981)
                    : const Color(0xFF283856),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSummaryHeader(int sessionCount) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131D2E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            children: [
              Text(
                '$sessionCount',
                style: const TextStyle(
                  color: Color(0xFF10B981),
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Số buổi tập',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
              ),
            ],
          ),
          Container(width: 1, height: 36, color: const Color(0xFF233352)),
          Column(
            children: [
              Text(
                '$_totalMinutes phút',
                style: const TextStyle(
                  color: Color(0xFF38BDF8),
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Tổng thời lượng',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.25),
        const Icon(
          Icons.sports_soccer_outlined,
          size: 64,
          color: Color(0xFF283856),
        ),
        const SizedBox(height: 16),
        const Text(
          'Chưa có phiên tập nào được lưu',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFF8FAFC),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Hãy hoàn thành một bài tập và lưu kết quả để xem lại tại đây.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildSessionCard(DrillSession session) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131D2E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF283856)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.timer_rounded,
              color: Color(0xFF10B981),
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.drillName,
                  style: const TextStyle(
                    color: Color(0xFFF8FAFC),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  session.summaryText,
                  style: const TextStyle(
                    color: Color(0xFF38BDF8),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  session.formattedDateTime,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Xóa phiên tập',
            onPressed: () => _deleteSession(session),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFFEF4444),
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}
