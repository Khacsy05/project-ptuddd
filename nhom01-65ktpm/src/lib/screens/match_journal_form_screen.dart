import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../models/match_journal.dart';
import '../services/match_journal_service.dart';

/// Form thêm / sửa nhật ký — Phân hệ 4 (Hà Văn Phong).
/// Gồm thông tin trận (đối thủ, tỉ số, phút, vị trí, sân) và thẻ tình huống.
class MatchJournalForm extends StatefulWidget {
  final MatchJournal? existing;
  final MatchJournalService service;
  final String userId;

  /// Tên đối thủ đã gặp, dùng để gợi ý khi gõ.
  final List<String> opponentSuggestions;

  const MatchJournalForm({
    super.key,
    required this.existing,
    required this.service,
    required this.userId,
    this.opponentSuggestions = const [],
  });

  @override
  State<MatchJournalForm> createState() => _MatchJournalFormState();
}

/// Dòng nhắc khi CSDL chưa chạy migration v2: nhật ký vẫn lưu được,
/// nhưng đối thủ, tỉ số, số phút, vị trí, sân và thẻ chưa được lưu.
class LegacySchemaNotice extends StatelessWidget {
  const LegacySchemaNotice({super.key});

  static const message =
      'CSDL chưa nâng cấp: nhật ký vẫn lưu bình thường, nhưng đối thủ, tỉ số, '
      'số phút, vị trí, sân và thẻ tình huống sẽ chưa được lưu.';

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.5)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Color(0xFFF59E0B), size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(message, style: TextStyle(color: Color(0xFFFCD34D), fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

/// Kiểm tra số liệu cá nhân không vượt tỉ số của đội.
/// Trả về thông báo lỗi, hoặc null nếu hợp lệ.
String? validateScoreAgainstStats({
  required int goals,
  required int assists,
  required int? scoreFor,
}) {
  if (scoreFor == null) return null;
  if (goals + assists > scoreFor) {
    return 'Bàn thắng + kiến tạo ($goals + $assists) không thể nhiều hơn số bàn của đội ($scoreFor).';
  }
  return null;
}

class _MatchJournalFormState extends State<MatchJournalForm> {
  final _formKey = GlobalKey<FormState>();
  late DateTime _date;
  late String _type;
  late int _rating;
  late final TextEditingController _goals;
  late final TextEditingController _assists;
  late final TextEditingController _review;
  late final TextEditingController _opponent;
  late final TextEditingController _scoreFor;
  late final TextEditingController _scoreAgainst;
  late final TextEditingController _minutes;
  late bool _hasScore;
  String? _position;
  bool? _isHome;
  late Set<String> _tags;
  String? _scoreError;
  String? _dateError;
  String? _imageUrl;
  XFile? _picked;
  bool _saving = false;
  bool _hasUnsavedChanges = false;
  bool _saved = false;
  bool _allowPop = false;
  final _opponentFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _date = e?.date ?? DateTime.now();
    _type = e?.matchType ?? 'Trận đấu';
    _rating = e?.rating ?? 3;
    _goals = TextEditingController(text: '${e?.goals ?? 0}');
    _assists = TextEditingController(text: '${e?.assists ?? 0}');
    _review = TextEditingController(text: e?.reviewContent ?? '');
    _imageUrl = e?.imageUrl;
    _opponent = TextEditingController(text: e?.opponent ?? '');
    _scoreFor = TextEditingController(text: '${e?.scoreFor ?? 0}');
    _scoreAgainst = TextEditingController(text: '${e?.scoreAgainst ?? 0}');
    _minutes = TextEditingController(text: e?.minutesPlayed?.toString() ?? '');
    // Nhật ký mới: mặc định ghi tỉ số. Nhật ký cũ: giữ nguyên trạng thái.
    _hasScore = e == null ? true : e.hasScore;
    _position = e?.position;
    _isHome = e?.isHome;
    _tags = {...?e?.tags};
    for (final c in [_goals, _assists, _review, _opponent, _scoreFor, _scoreAgainst, _minutes]) {
      c.addListener(_markChanged);
    }
  }

  /// Sửa tỉ số / bàn / kiến tạo thì cập nhật kết quả và ẩn lỗi cũ.
  void _clearScoreError() => setState(() => _scoreError = null);

  void _markChanged() {
    if (!_hasUnsavedChanges && mounted) {
      setState(() => _hasUnsavedChanges = true);
    }
  }

  Future<bool> _confirmDiscard() async {
    if (!_hasUnsavedChanges || _saved) return true;
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF162032),
            title: const Text('Bỏ thay đổi chưa lưu?', style: TextStyle(color: Colors.white)),
            content: const Text(
              'Thông tin bạn vừa nhập sẽ bị mất nếu thoát form.',
              style: TextStyle(color: Color(0xFF94A3B8)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Ở lại'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Bỏ thay đổi', style: TextStyle(color: Color(0xFFEF4444))),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  void dispose() {
    for (final c in [_goals, _assists, _review, _opponent, _scoreFor, _scoreAgainst, _minutes]) {
      c.dispose();
    }
    _opponentFocus.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
      if (picked != null) {
        setState(() {
          _date = picked;
          _dateError = null;
          _hasUnsavedChanges = true;
        });
      }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 75,
      );
      if (file != null) {
        setState(() {
          _picked = file;
          _hasUnsavedChanges = true;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể mở máy ảnh/thư viện: $e'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  void _adjustCounter(TextEditingController controller, int delta) {
    final current = int.tryParse(controller.text.trim()) ?? 0;
    final next = current + delta;
    if (next < 0) return;
    controller.text = '$next';
    _formKey.currentState?.validate();
  }

  Future<void> _save() async {
    if (_date.isAfter(DateTime.now())) {
      setState(() => _dateError = 'Ngày nhật ký không được ở tương lai.');
      return;
    }
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng kiểm tra lại thông tin số bàn thắng và kiến tạo!'),
          backgroundColor: Color(0xFFEF4444),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final isMatch = _type == 'Trận đấu';
    final goals = isMatch ? int.tryParse(_goals.text.trim()) ?? 0 : 0;
    final assists = isMatch ? int.tryParse(_assists.text.trim()) ?? 0 : 0;
    final scoreFor = isMatch && _hasScore ? int.tryParse(_scoreFor.text.trim()) ?? 0 : null;
    final scoreAgainst = isMatch && _hasScore ? int.tryParse(_scoreAgainst.text.trim()) ?? 0 : null;
    final minutes = int.tryParse(_minutes.text.trim());

    final scoreError = validateScoreAgainstStats(goals: goals, assists: assists, scoreFor: scoreFor);
    if (scoreError != null) {
      setState(() => _scoreError = scoreError);
      return;
    }
    setState(() => _scoreError = null);

    setState(() => _saving = true);
    try {
      var url = _imageUrl;
      if (_picked != null) {
        final bytes = await _picked!.readAsBytes();
        final ext = _picked!.name.contains('.') ? _picked!.name.split('.').last : 'jpg';
        url = await widget.service.uploadPhoto(
          userId: widget.userId,
          bytes: bytes,
          fileExtension: ext,
        );
      }
      await widget.service.save(MatchJournal(
        id: widget.existing?.id,
        userId: widget.userId,
        date: DateTime(_date.year, _date.month, _date.day),
        matchType: _type,
        rating: _rating,
        goals: goals,
        assists: assists,
        reviewContent: _review.text.trim().isEmpty ? null : _review.text.trim(),
        imageUrl: url,
        opponent: isMatch && _opponent.text.trim().isNotEmpty ? _opponent.text.trim() : null,
        scoreFor: scoreFor,
        scoreAgainst: scoreAgainst,
        minutesPlayed: minutes,
        position: _position,
        isHome: isMatch ? _isHome : null,
        tags: [
          ...MatchJournal.strengthTags.where(_tags.contains),
          ...MatchJournal.weaknessTags.where(_tags.contains),
        ],
      ));
      if (!mounted) return;
      _saved = true;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi lưu: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return PopScope(
      canPop: !_hasUnsavedChanges || _saved || _allowPop,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || _saved || _allowPop) return;
        final discard = await _confirmDiscard();
        if (!mounted) return;
        if (discard) {
          setState(() => _allowPop = true);
          Navigator.of(this.context).pop(false);
        }
      },
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, bottom + 20),
        child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('GHI NHẬT KÝ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              const Text(
                'Hôm nay xử lý bóng tốt pha nào? Pha nào bị mất bóng cần sửa?',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
              ),
              const SizedBox(height: 14),
              if (MatchJournalService.v2Missing == true) ...[
                const LegacySchemaNotice(),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  for (final t in MatchJournal.types) ...[
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Center(child: Text(t)),
                          selected: _type == t,
                          selectedColor: const Color(0xFF10B981),
                          onSelected: (_) => setState(() {
                            _type = t;
                            _hasUnsavedChanges = true;
                          }),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${_date.day.toString().padLeft(2, '0')}/${_date.month.toString().padLeft(2, '0')}/${_date.year}',
                  style: const TextStyle(color: Colors.white),
                ),
                trailing: const Icon(Icons.calendar_today, color: Color(0xFF38BDF8)),
                onTap: _pickDate,
              ),
              if (_dateError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _dateError!,
                      style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12),
                    ),
                  ),
                ),
              const Text('Phong độ', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
              Row(
                children: List.generate(5, (i) {
                  final n = i + 1;
                  return IconButton(
                    onPressed: () => setState(() {
                      _rating = n;
                      _hasUnsavedChanges = true;
                    }),
                    icon: Icon(n <= _rating ? Icons.star : Icons.star_border, color: const Color(0xFFF59E0B)),
                  );
                }),
              ),
              const SizedBox(height: 6),
              if (_type == 'Trận đấu') ...[
                _buildMatchInfoSection(),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildCounterField(_goals, 'Bàn thắng', onChanged: _clearScoreError)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildCounterField(_assists, 'Kiến tạo', onChanged: _clearScoreError)),
                  ],
                ),
                if (_scoreError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(_scoreError!, style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12)),
                  ),
              ] else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B111E),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF233352)),
                  ),
                  child: const Text(
                    'Thống kê bàn thắng và kiến tạo chỉ áp dụng cho nhật ký trận đấu.',
                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _buildMinutesAndPosition(),
              const SizedBox(height: 14),
              _buildTagsSection(),
              const SizedBox(height: 14),
              TextFormField(
                controller: _review,
                maxLines: 3,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Nhận xét sau trận',
                  labelStyle: const TextStyle(color: Color(0xFF94A3B8)),
                  hintText: 'Xử lý bóng, chuyền, sút, tranh chấp...',
                  hintStyle: const TextStyle(color: Color(0xFF475569)),
                  counterStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 10),
                  filled: true,
                  fillColor: const Color(0xFF0B111E),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF233352))),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF233352))),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5)),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Chọn ảnh'),
                  ),
                  TextButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera),
                    label: const Text('Chụp'),
                  ),
                  Expanded(
                    child: Text(
                      _picked?.name ?? (_imageUrl == null ? 'Chưa có ảnh' : 'Đã có ảnh'),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF10B981), foregroundColor: Colors.black),
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Đang lưu...' : 'LƯU NHẬT KÝ', style: const TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, {String? hint, IconData? icon}) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c, width: w),
        );
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF94A3B8)),
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF475569)),
      prefixIcon: icon == null ? null : Icon(icon, color: const Color(0xFF94A3B8), size: 20),
      isDense: true,
      filled: true,
      fillColor: const Color(0xFF0B111E),
      border: border(const Color(0xFF233352)),
      enabledBorder: border(const Color(0xFF233352)),
      focusedBorder: border(const Color(0xFF10B981), 1.5),
    );
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.w700),
        ),
      );

  /// Đối thủ (có gợi ý), sân nhà/khách và tỉ số.
  Widget _buildMatchInfoSection() {
    final result = _hasScore
        ? MatchJournal(
            userId: '',
            date: _date,
            rating: _rating,
            scoreFor: int.tryParse(_scoreFor.text.trim()) ?? 0,
            scoreAgainst: int.tryParse(_scoreAgainst.text.trim()) ?? 0,
          ).result
        : null;
    final resultColor = switch (result) {
      'Thắng' => const Color(0xFF10B981),
      'Thua' => const Color(0xFFEF4444),
      'Hòa' => const Color(0xFFF59E0B),
      _ => const Color(0xFF94A3B8),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Thông tin trận đấu'),
        RawAutocomplete<String>(
          textEditingController: _opponent,
          focusNode: _opponentFocus,
          optionsBuilder: (value) {
            final q = MatchJournal.searchKey(value.text);
            if (q.isEmpty) return widget.opponentSuggestions;
            return widget.opponentSuggestions.where((o) {
              final key = MatchJournal.searchKey(o);
              // Ẩn gợi ý khi đã gõ đúng y hệt tên đó.
              return key.contains(q) &&
                  MatchJournal.normalizeOpponent(o) != MatchJournal.normalizeOpponent(value.text);
            });
          },
          fieldViewBuilder: (context, controller, focusNode, onSubmit) => TextFormField(
            controller: controller,
            focusNode: focusNode,
            maxLength: 60,
            textCapitalization: TextCapitalization.words,
            style: const TextStyle(color: Colors.white),
            decoration: _inputDecoration('Đối thủ', hint: 'VD: FC Bách Khoa', icon: Icons.shield_outlined)
                .copyWith(counterText: ''),
          ),
          optionsViewBuilder: (context, onSelected, options) => Align(
            alignment: Alignment.topLeft,
            child: Material(
              color: const Color(0xFF162032),
              elevation: 6,
              borderRadius: BorderRadius.circular(12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 200, maxWidth: 320),
                child: ListView(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  children: [
                    for (final o in options)
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.history, size: 18, color: Color(0xFF94A3B8)),
                        title: Text(o, style: const TextStyle(color: Colors.white)),
                        onTap: () => onSelected(o),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SegmentedButton<bool?>(
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(
            backgroundColor: const Color(0xFF0B111E),
            foregroundColor: const Color(0xFF94A3B8),
            selectedBackgroundColor: const Color(0xFF10B981),
            selectedForegroundColor: Colors.black,
            side: const BorderSide(color: Color(0xFF233352)),
            visualDensity: VisualDensity.compact,
          ),
          segments: const [
            ButtonSegment(value: true, label: Text('Sân nhà'), icon: Icon(Icons.home_outlined, size: 16)),
            ButtonSegment(value: false, label: Text('Sân khách'), icon: Icon(Icons.flight_takeoff, size: 16)),
            ButtonSegment(value: null, label: Text('Không ghi')),
          ],
          selected: {_isHome},
          onSelectionChanged: (v) => setState(() {
            _isHome = v.first;
            _hasUnsavedChanges = true;
          }),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Expanded(
              child: Text('Ghi tỉ số trận', style: TextStyle(color: Colors.white, fontSize: 13)),
            ),
            if (result != null)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: resultColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: resultColor),
                ),
                child: Text(
                  result,
                  style: TextStyle(color: resultColor, fontWeight: FontWeight.w900, fontSize: 12),
                ),
              ),
            Switch(
              value: _hasScore,
              activeThumbColor: const Color(0xFF10B981),
              onChanged: (v) => setState(() {
                _hasScore = v;
                _scoreError = null;
                _hasUnsavedChanges = true;
              }),
            ),
          ],
        ),
        if (_hasScore)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildCounterField(_scoreFor, 'Đội mình', onChanged: _clearScoreError)),
              const Padding(
                padding: EdgeInsets.only(top: 30, left: 8, right: 8),
                child: Text('–', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
              ),
              Expanded(child: _buildCounterField(_scoreAgainst, 'Đối thủ', onChanged: _clearScoreError)),
            ],
          ),
      ],
    );
  }

  /// Số phút thi đấu và vị trí đá trong trận/buổi tập.
  Widget _buildMinutesAndPosition() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextFormField(
            controller: _minutes,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(color: Colors.white),
            decoration: _inputDecoration('Số phút', hint: 'VD: 90', icon: Icons.timer_outlined),
            validator: (val) {
              if (val == null || val.trim().isEmpty) return null;
              final n = int.tryParse(val.trim());
              if (n == null || n > 150) return 'Tối đa 150 phút';
              return null;
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<String?>(
            initialValue: _position,
            isExpanded: true,
            dropdownColor: const Color(0xFF131D2E),
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputDecoration('Vị trí'),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('Không ghi', overflow: TextOverflow.ellipsis),
              ),
              for (final p in MatchJournal.positions)
                DropdownMenuItem<String?>(value: p, child: Text(p, overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (v) => setState(() {
              _position = v;
              _hasUnsavedChanges = true;
            }),
          ),
        ),
      ],
    );
  }

  /// Thẻ tình huống: chọn nhanh pha làm tốt và lỗi cần sửa.
  Widget _buildTagsSection() {
    Widget group(String title, List<String> tags, Color color, IconData icon) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 4),
                Text(title, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in tags)
                  FilterChip(
                    label: Text(t),
                    selected: _tags.contains(t),
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    backgroundColor: const Color(0xFF0B111E),
                    selectedColor: color.withValues(alpha: 0.25),
                    side: BorderSide(color: _tags.contains(t) ? color : const Color(0xFF233352)),
                    labelStyle: TextStyle(
                      color: _tags.contains(t) ? Colors.white : const Color(0xFF94A3B8),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (on) => setState(() {
                      on ? _tags.add(t) : _tags.remove(t);
                      _hasUnsavedChanges = true;
                    }),
                  ),
              ],
            ),
          ],
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Thẻ tình huống'),
        group('Làm tốt', MatchJournal.strengthTags, const Color(0xFF10B981), Icons.thumb_up_alt_outlined),
        const SizedBox(height: 10),
        group('Cần khắc phục', MatchJournal.weaknessTags, const Color(0xFFEF4444), Icons.build_outlined),
      ],
    );
  }

  Widget _buildCounterField(TextEditingController controller, String label, {VoidCallback? onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0B111E),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF233352)),
          ),
          child: Row(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                splashRadius: 18,
                icon: const Icon(Icons.remove, size: 18, color: Color(0xFF94A3B8)),
                onPressed: () {
                  _adjustCounter(controller, -1);
                  onChanged?.call();
                },
              ),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (_) => onChanged?.call(),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Nhập số';
                    }
                    final n = int.tryParse(val.trim());
                    if (n == null || n < 0) {
                      return 'Cần số ≥ 0';
                    }
                    return null;
                  },
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                    border: InputBorder.none,
                    errorStyle: TextStyle(fontSize: 10, color: Color(0xFFEF4444)),
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                splashRadius: 18,
                icon: const Icon(Icons.add, size: 18, color: Color(0xFF10B981)),
                onPressed: () {
                  _adjustCounter(controller, 1);
                  onChanged?.call();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
