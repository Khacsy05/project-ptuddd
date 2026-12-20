import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/tactical_board.dart';
import '../models/tactical_presets.dart';
import '../services/tactical_board_service.dart';
import '../widgets/interactive_pitch_board.dart';
import 'tactical_board_editor_screen.dart';

/// Màn hình danh sách các sơ đồ chiến thuật đã lưu của cầu thủ.
class TacticalBoardListScreen extends StatefulWidget {
  final TacticalBoardService? service;
  final String userId;

  const TacticalBoardListScreen({
    super.key,
    this.service,
    this.userId = '',
  });

  @override
  State<TacticalBoardListScreen> createState() =>
      _TacticalBoardListScreenState();
}

class _TacticalBoardListScreenState extends State<TacticalBoardListScreen> {
  static const _bgColor = Color(0xFF0D1117);
  static const _cardColor = Color(0xFF1E293B);
  static const _primaryColor = Color(0xFF10B981);
  static const _secondaryColor = Color(0xFF38BDF8);
  static const _dangerColor = Color(0xFFEF4444);

  late final TacticalBoardService _service;
  final TextEditingController _searchCtrl = TextEditingController();

  List<TacticalBoard> _boards = [];
  String _selectedFormat = 'Tất cả';
  String _searchQuery = '';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? TacticalBoardService();
    _loadBoards();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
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

  Future<void> _loadBoards() async {
    final uid = _resolveUserId();
    if (uid.isEmpty) {
      setState(() {
        _loading = false;
        _error = 'Vui lòng đăng nhập để sử dụng bảng chiến thuật.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final list = await _service.listMine(uid);
      if (!mounted) return;
      setState(() => _boards = list);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Không thể tải danh sách sơ đồ: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openEditor([TacticalBoard? existing]) async {
    final uid = _resolveUserId();
    if (uid.isEmpty) return;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TacticalBoardEditorScreen(
          userId: uid,
          service: _service,
          existing: existing,
        ),
      ),
    );
    if (saved == true) _loadBoards();
  }

  Future<void> _confirmDelete(TacticalBoard board) async {
    if (board.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _cardColor,
        title: const Text('Xóa sơ đồ?', style: TextStyle(color: Colors.white)),
        content: Text(
          'Bạn muốn xóa "${board.title}"?',
          style: const TextStyle(color: Color(0xFF94A3B8)),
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
    try {
      await _service.delete(board.id!);
      if (mounted) _loadBoards();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi xóa: $e'), backgroundColor: _dangerColor),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final formats = ['Tất cả', ...TacticalPresets.formats];
    final filtered = TacticalBoard.filterBoards(
      _boards,
      format: _selectedFormat,
      query: _searchQuery,
    );

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _cardColor,
        foregroundColor: Colors.white,
        title: const Text(
          'Bảng Chiến Thuật 2D',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.black,
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add),
        label: const Text(
          'Tạo sơ đồ mới',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: _primaryColor),
            )
          : _error != null
              ? _buildErrorState()
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                      child: TextField(
                        key: const Key('tactical_search_field'),
                        controller: _searchCtrl,
                        style: const TextStyle(color: Colors.white),
                        onChanged: (v) => setState(() => _searchQuery = v),
                        decoration: InputDecoration(
                          hintText: 'Tìm sơ đồ, chiến thuật...',
                          hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                          prefixIcon: const Icon(Icons.search,
                              color: Color(0xFF94A3B8)),
                          filled: true,
                          fillColor: _cardColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: formats.map((f) {
                            final selected = _selectedFormat == f;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(f),
                                selected: selected,
                                selectedColor: _primaryColor,
                                backgroundColor: _cardColor,
                                labelStyle: TextStyle(
                                  color: selected
                                      ? Colors.black
                                      : const Color(0xFFCBD5E1),
                                  fontWeight: FontWeight.w600,
                                ),
                                onSelected: (_) =>
                                    setState(() => _selectedFormat = f),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(
                              child: Text(
                                'Chưa có sơ đồ chiến thuật nào.',
                                style: TextStyle(color: Color(0xFF94A3B8)),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) =>
                                  _buildBoardCard(filtered[index]),
                            ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sports_soccer_outlined,
                color: _dangerColor, size: 44),
            const SizedBox(height: 12),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFCBD5E1)),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadBoards,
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

  Widget _buildBoardCard(TacticalBoard board) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  board.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Sửa',
                icon: const Icon(Icons.edit_outlined,
                    color: Color(0xFF94A3B8), size: 18),
                onPressed: () => _openEditor(board),
              ),
              if (board.id != null)
                IconButton(
                  tooltip: 'Xóa',
                  icon: const Icon(Icons.delete_outline,
                      color: _dangerColor, size: 18),
                  onPressed: () => _confirmDelete(board),
                ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _badge(board.matchFormat, _secondaryColor),
              _badge(board.formation, _primaryColor),
              _badge(board.playerRole, const Color(0xFFF59E0B)),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 150,
            child: InteractivePitchBoard(
              markers: board.markers,
              readOnly: true,
            ),
          ),
          if (board.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              board.notes,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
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
