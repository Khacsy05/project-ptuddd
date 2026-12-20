import 'package:flutter/material.dart';
import '../models/tactical_board.dart';
import '../models/tactical_marker.dart';
import '../models/tactical_presets.dart';
import '../services/tactical_board_service.dart';
import '../widgets/interactive_pitch_board.dart';

/// Màn hình tạo hoặc chỉnh sửa sơ đồ chiến thuật 2D.
class TacticalBoardEditorScreen extends StatefulWidget {
  final String userId;
  final TacticalBoardService service;
  final TacticalBoard? existing;

  const TacticalBoardEditorScreen({
    super.key,
    required this.userId,
    required this.service,
    this.existing,
  });

  @override
  State<TacticalBoardEditorScreen> createState() =>
      _TacticalBoardEditorScreenState();
}

class _TacticalBoardEditorScreenState extends State<TacticalBoardEditorScreen> {
  static const _bgColor = Color(0xFF0D1117);
  static const _cardColor = Color(0xFF1E293B);
  static const _primaryColor = Color(0xFF10B981);
  static const _dangerColor = Color(0xFFEF4444);
  static const int _maxOpponents = 5;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _notesCtrl;

  late String _matchFormat;
  late String _formation;
  late String _playerRole;
  late List<TacticalMarker> _markers;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _titleCtrl = TextEditingController(text: ex?.title ?? '');
    _notesCtrl = TextEditingController(text: ex?.notes ?? '');
    _matchFormat = TacticalPresets.formats.contains(ex?.matchFormat)
        ? ex!.matchFormat
        : '7v7';
    final availableFormations = TacticalPresets.formationsFor(_matchFormat);
    _formation = availableFormations.contains(ex?.formation)
        ? ex!.formation
        : availableFormations.first;
    _playerRole = TacticalPresets.playerRoles.contains(ex?.playerRole)
        ? ex!.playerRole
        : 'Tiền đạo';
    _markers = ex != null && ex.markers.isNotEmpty
        ? List<TacticalMarker>.from(ex.markers)
        : TacticalPresets.buildFormationMarkers(_matchFormat, _formation);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _applyFormationPreset(String format, String formation) {
    final opponents = _markers.where((m) => m.isOpponent).toList();
    final teamMarkers = TacticalPresets.buildFormationMarkers(format, formation);
    setState(() {
      _matchFormat = format;
      _formation = formation;
      _markers = [...teamMarkers, ...opponents];
    });
  }

  void _addOpponent() {
    final opponents = _markers.where((m) => m.isOpponent).toList();
    if (opponents.length >= _maxOpponents) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tối đa 5 cầu thủ đối thủ'),
          backgroundColor: Color(0xFFF59E0B),
        ),
      );
      return;
    }

    int nextNum = 1;
    while (opponents.any((m) => m.id == 'opp_$nextNum')) {
      nextNum++;
    }
    final newOpp = TacticalMarker(
      id: 'opp_$nextNum',
      label: 'Đ$nextNum',
      x: 0.20 + ((nextNum - 1) * 0.15),
      y: 0.30,
      isOpponent: true,
    ).clamped();

    setState(() {
      _markers = [..._markers, newOpp];
    });
  }

  void _removeLastOpponent() {
    final idx = _markers.lastIndexWhere((m) => m.isOpponent);
    if (idx == -1) return;
    final copy = List<TacticalMarker>.from(_markers)..removeAt(idx);
    setState(() => _markers = copy);
  }

  void _onMarkerTap(TacticalMarker tapped) {
    setState(() {
      _markers = TacticalPresets.selectMyMarker(_markers, tapped.id);
    });
  }

  void _onMarkerMoved(TacticalMarker updated) {
    final idx = _markers.indexWhere((m) => m.id == updated.id);
    if (idx == -1) return;
    final copy = List<TacticalMarker>.from(_markers);
    copy[idx] = updated;
    setState(() => _markers = copy);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final board = TacticalBoard(
        id: widget.existing?.id,
        userId: widget.userId,
        title: _titleCtrl.text.trim(),
        matchFormat: _matchFormat,
        formation: _formation,
        playerRole: _playerRole,
        markers: _markers,
        notes: _notesCtrl.text.trim(),
      );
      await widget.service.save(board);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể lưu sơ đồ: $e'),
          backgroundColor: _dangerColor,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formations = TacticalPresets.formationsFor(_matchFormat);
    final opponentCount = _markers.where((m) => m.isOpponent).length;

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _cardColor,
        foregroundColor: Colors.white,
        title: Text(
          widget.existing == null ? 'Tạo Sơ Đồ Chiến Thuật' : 'Chỉnh Sửa Sơ Đồ',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ElevatedButton.icon(
            key: const Key('tactical_save_button'),
            onPressed: _saving ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.save),
            label: Text(
              _saving ? 'Đang lưu...' : 'Lưu sơ đồ chiến thuật',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            TextFormField(
              key: const Key('tactical_title_field'),
              controller: _titleCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDecoration('Tên sơ đồ chiến thuật'),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Vui lòng nhập tên sơ đồ chiến thuật';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _matchFormat,
                    dropdownColor: _cardColor,
                    style: const TextStyle(color: Colors.white),
                    decoration: _inputDecoration('Thể thức sân'),
                    items: TacticalPresets.formats
                        .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        final firstFormation =
                            TacticalPresets.formationsFor(val).first;
                        _applyFormationPreset(val, firstFormation);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _formation,
                    dropdownColor: _cardColor,
                    style: const TextStyle(color: Colors.white),
                    decoration: _inputDecoration('Sơ đồ mẫu'),
                    items: formations
                        .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        _applyFormationPreset(_matchFormat, val);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _playerRole,
              dropdownColor: _cardColor,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDecoration('Vai trò của tôi'),
              items: TacticalPresets.playerRoles
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _playerRole = val);
              },
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Kéo thả cầu thủ • Chạm để đánh dấu vị trí của tôi (vàng)',
                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      _applyFormationPreset(_matchFormat, _formation),
                  child: const Text('Đặt lại'),
                ),
              ],
            ),
            SizedBox(
              height: 360,
              child: InteractivePitchBoard(
                markers: _markers,
                onMarkerTap: _onMarkerTap,
                onMarkerMoved: _onMarkerMoved,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('add_opponent_button'),
                    onPressed: _addOpponent,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _dangerColor,
                      side: const BorderSide(color: _dangerColor),
                    ),
                    icon: const Icon(Icons.person_add_alt_1, size: 18),
                    label: Text('Thêm đối thủ ($opponentCount/$_maxOpponents)'),
                  ),
                ),
                const SizedBox(width: 10),
                if (opponentCount > 0)
                  OutlinedButton.icon(
                    onPressed: _removeLastOpponent,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF94A3B8),
                      side: const BorderSide(color: Color(0xFF334155)),
                    ),
                    icon: const Icon(Icons.remove_circle_outline, size: 18),
                    label: const Text('Bớt đối thủ'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration:
                  _inputDecoration('Ghi chú chiến thuật (tấn công / phòng ngự)'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    ),
  );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
      filled: true,
      fillColor: _cardColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF334155)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF334155)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primaryColor),
      ),
    );
  }
}
