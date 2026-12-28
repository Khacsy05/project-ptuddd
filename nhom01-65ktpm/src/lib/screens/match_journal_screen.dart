import 'package:flutter/material.dart';
import '../models/match_insights.dart';
import '../models/match_journal.dart';
import '../services/auth_service.dart';
import '../services/match_journal_service.dart';
import 'match_head_to_head_sheet.dart';
import 'match_journal_form_screen.dart';
import 'match_share_sheet.dart';

/// Nhật ký trận đấu & buổi tập — Hà Văn Phong.
/// Ghi phong độ 1–5 sao, bàn thắng, kiến tạo, nhận xét, ảnh sân,
/// đối thủ + tỉ số (lịch sử đối đầu), thẻ tình huống và thẻ chia sẻ.
class MatchJournalScreen extends StatefulWidget {
  /// Chỉ dùng cho test / xem trước: thay service Supabase và người dùng.
  /// App thật để trống => dùng Supabase và tài khoản đang đăng nhập.
  final MatchJournalService? service;
  final String? userId;

  const MatchJournalScreen({super.key, this.service, this.userId});

  @override
  State<MatchJournalScreen> createState() => _MatchJournalScreenState();
}

class _MatchJournalScreenState extends State<MatchJournalScreen> {
  final _auth = AuthService();
  late final MatchJournalService _service = widget.service ?? MatchJournalService();

  String? get _userId => widget.userId ?? _auth.currentUser?.id;

  List<MatchJournal> _items = [];
  bool _loading = true;
  String? _error;

  String _filterType = 'Tất cả'; // Tất cả, Trận đấu, Buổi tập
  String _dateFilter = 'Mọi lúc'; // Mọi lúc, 7 ngày, 30 ngày
  String _sortMode = 'Ngày mới nhất';
  int? _ratingFilter;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final PageController _pageController = PageController();

  static const List<String> _tabs = ['Tất cả', 'Trận đấu', 'Buổi tập'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final userId = _userId;
    if (userId == null) {
      setState(() {
        _loading = false;
        _error = 'Chưa đăng nhập';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await _service.listMine(userId);
      if (!mounted) return;
      setState(() => _items = items);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm([MatchJournal? existing]) async {
    final userId = _userId;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại!')),
      );
      return;
    }
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF131C2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => MatchJournalForm(
        existing: existing,
        service: _service,
        userId: userId,
        opponentSuggestions: MatchInsights.opponentNames(_items),
      ),
    );
    if (saved != true) return;
    if (_service.lastSaveWasLegacy && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Đã lưu nhật ký. ${LegacySchemaNotice.message}'),
        duration: Duration(seconds: 5),
      ));
    }
    _load();
  }

  Future<void> _remove(MatchJournal item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF162032),
        title: const Text('Xóa nhật ký?', style: TextStyle(color: Colors.white)),
        content: Text(
          '${item.matchType} ngày ${item.dateLabel}',
          style: const TextStyle(color: Color(0xFF94A3B8)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Xóa')),
        ],
      ),
    );
    if (ok != true || item.id == null) return;
    try {
      await _service.delete(item.id!);
      _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi xóa: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tính toán thống kê tổng hợp cá nhân
    final totalMatches = _items.length;
    final totalGoals = _items.fold(0, (sum, item) => sum + item.goals);
    final totalAssists = _items.fold(0, (sum, item) => sum + item.assists);
    final avgRating = totalMatches == 0
        ? 0.0
        : _items.fold(0.0, (sum, item) => sum + item.rating) / totalMatches;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF131C2E),
        title: const Text('NHẬT KÝ TRẬN ĐẤU & HIỆU SUẤT', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        actions: [
          IconButton(
            tooltip: 'Lịch sử đối đầu',
            icon: const Icon(Icons.compare_arrows),
            onPressed: _loading || _error != null ? null : () => showOpponentsSheet(context, _items),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF10B981),
        foregroundColor: Colors.black,
        onPressed: _userId == null ? null : () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('GHI NHẬT KÝ', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF10B981)))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFEF4444))),
                  ),
                )
              : Column(
                  children: [
                    // 1. Header Thống kê hiệu suất cá nhân
                    Container(
                      margin: const EdgeInsets.all(14),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF131D2E), Color(0xFF18243A)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF283856)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem('Tổng số', '$totalMatches', Icons.sports_soccer, const Color(0xFF38BDF8)),
                          _buildStatItem('Bàn thắng', '$totalGoals', Icons.sports, const Color(0xFF10B981)),
                          _buildStatItem('Kiến tạo', '$totalAssists', Icons.trending_up, const Color(0xFFF59E0B)),
                          _buildStatItem('Sao TB', avgRating.toStringAsFixed(1), Icons.star, const Color(0xFFF59E0B)),
                        ],
                      ),
                    ),

                    // 1b. Lỗi lặp lại trong 5 nhật ký gần nhất (từ thẻ tình huống)
                    _buildRecurringWeaknessBanner(),

                    // 2. Thanh tìm kiếm và Bộ lọc
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Column(
                        children: [
                          TextField(
                            controller: _searchController,
                            onChanged: (val) => setState(() => _searchQuery = val),
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                            decoration: InputDecoration(
                              hintText: 'Tìm nhận xét, đối thủ, thẻ, ngày...',
                              hintStyle: const TextStyle(color: Color(0xFF64748B)),
                              prefixIcon: const Icon(Icons.search, color: Color(0xFF94A3B8), size: 20),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, color: Color(0xFF94A3B8), size: 18),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                    )
                                  : null,
                              filled: true,
                              fillColor: const Color(0xFF131D2E),
                              contentPadding: const EdgeInsets.symmetric(vertical: 10),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF283856))),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF283856))),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5)),
                            ),
                          ),
                          const SizedBox(height: 10),
                          _buildSlidingTabs(),
                          const SizedBox(height: 8),
                          _buildDateFilter(),
                          const SizedBox(height: 8),
                          _buildSortMenu(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // 3. PageView với hiệu ứng trượt mượt mà giữa các tab lọc
                    Expanded(
                      child: PageView(
                        controller: _pageController,
                        onPageChanged: (index) {
                          setState(() {
                            _filterType = _tabs[index];
                          });
                        },
                        children: [
                          _buildJournalListView(_items), // Tất cả
                          _buildJournalListView(_items.where((i) => i.matchType == 'Trận đấu').toList()), // Trận đấu
                          _buildJournalListView(_items.where((i) => i.matchType == 'Buổi tập').toList()), // Buổi tập
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildRecurringWeaknessBanner() {
    final recurring = MatchInsights.recurringTags(_items);
    if (recurring.isEmpty) return const SizedBox.shrink();
    final top = recurring.first;
    final others = recurring.skip(1).take(2).map((t) => t.tag).join(', ');
    return GestureDetector(
      onTap: () {
        _searchController.text = top.tag;
        setState(() => _searchQuery = top.tag);
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444).withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            const Icon(Icons.repeat, color: Color(0xFFFCA5A5), size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12),
                  children: [
                    const TextSpan(text: 'Lỗi lặp lại: '),
                    TextSpan(
                      text: '${top.tag} (${top.count}/5 trận gần nhất)',
                      style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                    if (others.isNotEmpty) TextSpan(text: ' • cũng hay gặp: $others'),
                  ],
                ),
              ),
            ),
            const Icon(Icons.search, color: Color(0xFFFCA5A5), size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
          ],
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildSlidingTabs() {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFF131D2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF283856)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tabWidth = constraints.maxWidth / _tabs.length;
          return AnimatedBuilder(
            animation: _pageController,
            builder: (context, _) {
              final raw = _pageController.hasClients
                  ? (_pageController.page ?? _tabs.indexOf(_filterType).toDouble())
                  : _tabs.indexOf(_filterType).toDouble();
              final page = raw.clamp(0.0, (_tabs.length - 1).toDouble());
              final active = page.round().clamp(0, _tabs.length - 1);
              return Stack(
                children: [
                  Positioned(
                    left: page * tabWidth,
                    width: tabWidth,
                    top: 2,
                    bottom: 2,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < _tabs.length; i++)
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              _pageController.animateToPage(
                                i,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            },
                            child: Center(
                              child: Text(
                                _tabs[i],
                                style: TextStyle(
                                  color: i == active ? Colors.black : const Color(0xFF94A3B8),
                                  fontWeight: i == active ? FontWeight.w900 : FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildDateFilter() {
    return Row(
      children: [
        const Icon(Icons.calendar_month, size: 16, color: Color(0xFF94A3B8)),
        const SizedBox(width: 8),
        const Text('Thời gian:', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
        const SizedBox(width: 8),
        for (final option in ['Mọi lúc', '7 ngày', '30 ngày']) ...[
          if (option != 'Mọi lúc') const SizedBox(width: 6),
          ChoiceChip(
            label: Text(option),
            selected: _dateFilter == option,
            showCheckmark: false,
            visualDensity: VisualDensity.compact,
            selectedColor: const Color(0xFF10B981),
            backgroundColor: const Color(0xFF131D2E),
            side: BorderSide(
              color: _dateFilter == option ? const Color(0xFF10B981) : const Color(0xFF283856),
            ),
            labelStyle: TextStyle(
              color: _dateFilter == option ? Colors.black : const Color(0xFF94A3B8),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
            onSelected: (_) => setState(() => _dateFilter = option),
          ),
        ],
      ],
    );
  }

  Widget _buildSortMenu() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          initialValue: _sortMode,
          dropdownColor: const Color(0xFF131D2E),
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: const InputDecoration(
            labelText: 'Sắp xếp trên máy',
            labelStyle: TextStyle(color: Color(0xFF94A3B8)),
            isDense: true,
          ),
          items: [
            for (final mode in MatchJournal.sorts)
              DropdownMenuItem(value: mode, child: Text(mode)),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _sortMode = value);
          },
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          children: [
            ChoiceChip(
              label: const Text('Mọi sao'),
              selected: _ratingFilter == null,
              showCheckmark: false,
              visualDensity: VisualDensity.compact,
              selectedColor: const Color(0xFF10B981),
              backgroundColor: const Color(0xFF131D2E),
              labelStyle: TextStyle(
                color: _ratingFilter == null ? Colors.black : const Color(0xFF94A3B8),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
              onSelected: (_) => setState(() => _ratingFilter = null),
            ),
            for (var rating = 1; rating <= 5; rating++)
              ChoiceChip(
                label: Text('$rating sao'),
                selected: _ratingFilter == rating,
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                selectedColor: const Color(0xFFF59E0B),
                backgroundColor: const Color(0xFF131D2E),
                labelStyle: TextStyle(
                  color: _ratingFilter == rating ? Colors.black : const Color(0xFF94A3B8),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
                onSelected: (_) => setState(() => _ratingFilter = rating),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildJournalListView(List<MatchJournal> sourceItems) {
    final cutoff = switch (_dateFilter) {
      '7 ngày' => DateTime.now().subtract(const Duration(days: 7)),
      '30 ngày' => DateTime.now().subtract(const Duration(days: 30)),
      _ => null,
    };
    final list = sourceItems.where((item) {
      if (_ratingFilter != null && item.rating != _ratingFilter) {
        return false;
      }
      if (cutoff != null && item.date.isBefore(DateTime(cutoff.year, cutoff.month, cutoff.day))) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        // So khớp không phân biệt dấu: "mat bong" tìm được "Mất bóng".
        final q = MatchJournal.searchKey(_searchQuery);
        bool has(String? text) => MatchJournal.searchKey(text ?? '').contains(q);
        final matchReview = has(item.reviewContent);
        final matchType = has(item.matchType);
        final matchDate = item.dateLabel.contains(_searchQuery.trim());
        final matchOpponent = has(item.opponent);
        final matchTag = item.tags.any(has);
        return matchReview || matchType || matchDate || matchOpponent || matchTag;
      }
      return true;
    }).toList();
    final sorted = MatchJournal.sorted(list, _sortMode);

    if (list.isEmpty) {
      final message = _items.isEmpty
          ? 'Chưa có nhật ký.\nGhi lại phong độ sau trận hoặc buổi tập.'
          : _dateFilter != 'Mọi lúc' && sourceItems.isEmpty
              ? 'Không có nhật ký trong khoảng $_dateFilter.'
              : 'Không tìm thấy nhật ký phù hợp.';
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.event_note, size: 38, color: Color(0xFF64748B)),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF94A3B8)),
              ),
              if (_dateFilter != 'Mọi lúc' && sourceItems.isEmpty) ...[
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => setState(() => _dateFilter = 'Mọi lúc'),
                  child: const Text('Xem toàn bộ nhật ký'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 88),
        itemCount: sorted.length,
        itemBuilder: (_, i) => _card(sorted[i]),
      ),
    );
  }

  void _showFullScreenImage(String imageUrl) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: Center(
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stack) => const Text(
                    'Không thể tải ảnh',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(MatchJournal j) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF131D2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF283856)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openForm(j),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (j.imageUrl != null && j.imageUrl!.startsWith('http'))
                GestureDetector(
                  onTap: () => _showFullScreenImage(j.imageUrl!),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      j.imageUrl!,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) => _thumbPlaceholder(),
                    ),
                  ),
                )
              else
                _thumbPlaceholder(),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${j.matchType} • ${j.dateLabel}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                    ),
                    if (j.matchType == 'Trận đấu' && (j.hasOpponent || j.hasScore)) ...[
                      const SizedBox(height: 4),
                      _buildMatchupLine(j),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      '${'★' * j.rating}${'☆' * (5 - j.rating)}   ${j.goals} bàn • ${j.assists} kiến tạo',
                      style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 13),
                    ),
                    if ((j.reviewContent ?? '').isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        j.reviewContent!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                      ),
                    ],
                    if (j.tags.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      _buildTagChips(j),
                    ],
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    tooltip: 'Chia sẻ thẻ trận đấu',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => showMatchShareSheet(context, j, history: _items),
                    icon: const Icon(Icons.ios_share, color: Color(0xFF38BDF8), size: 20),
                  ),
                  IconButton(
                    tooltip: 'Xóa',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _remove(j),
                    icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444), size: 20),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// "vs Đối thủ  3 - 1  THẮNG" — chạm tên đối thủ để xem lịch sử đối đầu.
  Widget _buildMatchupLine(MatchJournal j) {
    final color = resultColor(j.result);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: [
        if (j.hasOpponent)
          InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () => showHeadToHeadSheet(context, _items, j.opponent!),
            child: Text(
              'vs ${j.opponent!.trim()}',
              style: const TextStyle(
                color: Color(0xFF38BDF8),
                fontWeight: FontWeight.w700,
                fontSize: 12,
                decoration: TextDecoration.underline,
                decorationColor: Color(0xFF38BDF8),
              ),
            ),
          ),
        if (j.scoreLabel != null)
          Text(j.scoreLabel!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
        if (j.result != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              j.result!.toUpperCase(),
              style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900),
            ),
          ),
      ],
    );
  }

  Widget _buildTagChips(MatchJournal j) {
    const maxShown = 3;
    final shown = j.tags.take(maxShown).toList();
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final t in shown)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: (MatchJournal.strengthTags.contains(t) ? const Color(0xFF10B981) : const Color(0xFFEF4444))
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              t,
              style: TextStyle(
                color: MatchJournal.strengthTags.contains(t) ? const Color(0xFF6EE7B7) : const Color(0xFFFCA5A5),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        if (j.tags.length > maxShown)
          Text('+${j.tags.length - maxShown}', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10)),
      ],
    );
  }

  Widget _thumbPlaceholder() {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: const Color(0xFF0A0E17),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(Icons.stadium, color: Color(0xFF10B981)),
    );
  }
}
