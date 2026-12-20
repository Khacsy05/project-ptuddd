import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/body_metric_log.dart';
import '../models/injury_log.dart';
import '../services/body_injury_service.dart';
import '../widgets/body_metric_form_sheet.dart';
import '../widgets/injury_form_sheet.dart';

/// Màn hình Sổ tay Thể trạng & Chấn thương của cầu thủ.
class BodyInjuryScreen extends StatefulWidget {
  final BodyInjuryService? service;
  final String userId;

  const BodyInjuryScreen({
    super.key,
    this.service,
    this.userId = '',
  });

  @override
  State<BodyInjuryScreen> createState() => _BodyInjuryScreenState();
}

class _BodyInjuryScreenState extends State<BodyInjuryScreen>
    with SingleTickerProviderStateMixin {
  static const _bgColor = Color(0xFF0D1117);
  static const _cardColor = Color(0xFF1E293B);
  static const _primaryColor = Color(0xFF10B981);
  static const _secondaryColor = Color(0xFF38BDF8);
  static const _dangerColor = Color(0xFFEF4444);

  late final BodyInjuryService _service;
  late final TabController _tabController;

  List<BodyMetricLog> _metrics = [];
  List<InjuryLog> _injuries = [];
  String _injuryFilter = 'Tất cả';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? BodyInjuryService();
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(() {
        if (mounted) setState(() {});
      });
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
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

  Future<void> _loadData() async {
    final uid = _resolveUserId();
    if (uid.isEmpty) {
      setState(() {
        _loading = false;
        _error = 'Vui lòng đăng nhập để sử dụng sổ tay thể trạng.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        _service.listMetrics(uid),
        _service.listInjuries(uid),
      ]);
      if (!mounted) return;
      setState(() {
        _metrics = results[0] as List<BodyMetricLog>;
        _injuries = results[1] as List<InjuryLog>;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Không thể tải dữ liệu thể trạng: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openMetricForm([BodyMetricLog? existing]) async {
    final uid = _resolveUserId();
    if (uid.isEmpty) return;
    final saved = await showBodyMetricFormSheet(
      context,
      userId: uid,
      service: _service,
      existing: existing,
    );
    if (saved == true) _loadData();
  }

  Future<void> _openInjuryForm([InjuryLog? existing]) async {
    final uid = _resolveUserId();
    if (uid.isEmpty) return;
    final saved = await showInjuryFormSheet(
      context,
      userId: uid,
      service: _service,
      existing: existing,
    );
    if (saved == true) _loadData();
  }

  Future<void> _markRecovered(InjuryLog injury) async {
    try {
      await _service.markRecovered(injury);
      if (!mounted) return;
      await _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể cập nhật trạng thái: $e'),
          backgroundColor: _dangerColor,
        ),
      );
    }
  }

  Future<void> _confirmDelete({
    required String title,
    required Future<void> Function() onDelete,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _cardColor,
        title: const Text('Xác nhận xóa', style: TextStyle(color: Colors.white)),
        content: Text(title, style: const TextStyle(color: Color(0xFF94A3B8))),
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
    try {
      await onDelete();
      if (mounted) _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi xóa: $e'), backgroundColor: _dangerColor),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = BodyInjuryService.summarize(_metrics, _injuries);
    final isMetricTab = _tabController.index == 0;

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _cardColor,
        foregroundColor: Colors.white,
        title: const Text(
          'Thể Trạng & Chấn Thương',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: _primaryColor,
          labelColor: _primaryColor,
          unselectedLabelColor: const Color(0xFF94A3B8),
          tabs: const [
            Tab(text: 'Chỉ số cơ thể'),
            Tab(text: 'Chấn thương'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.black,
        onPressed: () => isMetricTab ? _openMetricForm() : _openInjuryForm(),
        icon: const Icon(Icons.add),
        label: Text(
          isMetricTab ? 'Ghi chỉ số' : 'Ghi chấn thương',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _buildBody(summary),
    );
  }

  Widget _buildBody(BodyInjurySummary summary) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: _primaryColor),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.health_and_safety_outlined,
                  color: _dangerColor, size: 44),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFCBD5E1)),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  foregroundColor: Colors.black,
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        _buildSummaryCard(summary),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildMetricsTab(),
              _buildInjuriesTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(BodyInjurySummary summary) {
    final latest = summary.latestMetric;
    final bmiValue = latest != null ? latest.bmi.toStringAsFixed(1) : '--';
    final bmiLabel = latest != null ? latest.bmiCategory : 'Chưa có';
    final weightLabel =
        latest != null ? '${latest.weightKg.toStringAsFixed(1)} kg' : '--';
    final readinessLabel = latest != null ? '${latest.readinessScore}/5' : '--';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _primaryColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'BMI gần nhất',
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          bmiValue,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: _primaryColor.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            bmiLabel,
                            style: const TextStyle(
                              color: _primaryColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: (summary.activeInjuryCount > 0
                          ? _dangerColor
                          : _primaryColor)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Đang hồi phục: ${summary.activeInjuryCount}',
                  style: TextStyle(
                    color: summary.activeInjuryCount > 0
                        ? _dangerColor
                        : _primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _miniStat('Cân nặng', weightLabel, _secondaryColor),
              const SizedBox(width: 16),
              _miniStat('Sẵn sàng', readinessLabel, _primaryColor),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value, Color color) {
    return Row(
      children: [
        Text('$label: ', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricsTab() {
    if (_metrics.isEmpty) {
      return const Center(
        child: Text(
          'Chưa có bản ghi chỉ số cơ thể nào.',
          style: TextStyle(color: Color(0xFF94A3B8)),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: _metrics.length,
      itemBuilder: (context, index) {
        final item = _metrics[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.dateLabel,
                    style: const TextStyle(
                      color: _secondaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Sửa',
                        icon: const Icon(Icons.edit_outlined,
                            color: Color(0xFF94A3B8), size: 18),
                        onPressed: () => _openMetricForm(item),
                      ),
                      if (item.id != null)
                        IconButton(
                          tooltip: 'Xóa',
                          icon: const Icon(Icons.delete_outline,
                              color: _dangerColor, size: 18),
                          onPressed: () => _confirmDelete(
                            title: 'Xóa bản ghi ngày ${item.dateLabel}?',
                            onDelete: () => _service.deleteMetric(item.id!),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              Text(
                '${item.weightKg.toStringAsFixed(1)} kg • ${item.heightCm.toStringAsFixed(0)} cm • BMI ${item.bmi.toStringAsFixed(1)} (${item.bmiCategory})',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Sẵn sàng: ${item.readinessScore}/5 • Ngủ: ${item.sleepHours.toStringAsFixed(1)}h',
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
              ),
              if (item.note.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  item.note,
                  style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildInjuriesTab() {
    final filtered = InjuryLog.filterByStatus(_injuries, _injuryFilter);
    final filters = ['Tất cả', ...kInjuryStatuses];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: filters.map((f) {
              final selected = _injuryFilter == f;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(f),
                  selected: selected,
                  selectedColor: _primaryColor,
                  backgroundColor: _cardColor,
                  labelStyle: TextStyle(
                    color: selected ? Colors.black : const Color(0xFFCBD5E1),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  onSelected: (_) => setState(() => _injuryFilter = f),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(
                  child: Text(
                    'Không có bản ghi chấn thương phù hợp.',
                    style: TextStyle(color: Color(0xFF94A3B8)),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final injury = filtered[index];
                    final statusColor =
                        injury.isActive ? _dangerColor : _primaryColor;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  injury.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Sửa',
                                icon: const Icon(Icons.edit_outlined,
                                    color: Color(0xFF94A3B8), size: 18),
                                onPressed: () => _openInjuryForm(injury),
                              ),
                              if (injury.id != null)
                                IconButton(
                                  tooltip: 'Xóa',
                                  icon: const Icon(Icons.delete_outline,
                                      color: _dangerColor, size: 18),
                                  onPressed: () => _confirmDelete(
                                    title: 'Xóa chấn thương "${injury.title}"?',
                                    onDelete: () =>
                                        _service.deleteInjury(injury.id!),
                                  ),
                                ),
                            ],
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _chipBadge(injury.bodyPart, _secondaryColor),
                              _chipBadge(
                                  injury.severity, const Color(0xFFF59E0B)),
                              _chipBadge(injury.status, statusColor),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ngày chấn thương: ${injury.injuredDateLabel}'
                            '${injury.recoveredDateLabel != null ? ' • Hồi phục: ${injury.recoveredDateLabel}' : ''}',
                            style: const TextStyle(
                                color: Color(0xFF94A3B8), fontSize: 12),
                          ),
                          if (injury.recoveryNote.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              injury.recoveryNote,
                              style: const TextStyle(
                                  color: Color(0xFFCBD5E1), fontSize: 13),
                            ),
                          ],
                          if (injury.isActive) ...[
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerRight,
                              child: OutlinedButton.icon(
                                onPressed: () => _markRecovered(injury),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: _primaryColor,
                                  side: const BorderSide(color: _primaryColor),
                                ),
                                icon: const Icon(Icons.check_circle_outline,
                                    size: 16),
                                label: const Text('Đánh dấu đã hồi phục'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _chipBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
