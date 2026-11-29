import 'package:flutter/material.dart';
import '../models/drill_item.dart';

Future<DrillItem?> showAddDrillSheet(BuildContext context) {
  return showModalBottomSheet<DrillItem>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF131D2E),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const _AddDrillSheetBody(),
  );
}

class _AddDrillSheetBody extends StatefulWidget {
  const _AddDrillSheetBody();

  @override
  State<_AddDrillSheetBody> createState() => _AddDrillSheetBodyState();
}

class _AddDrillSheetBodyState extends State<_AddDrillSheetBody> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  String _category = 'Kỹ thuật';
  int _minutes = 10;
  int _sets = 3;
  int _restSeconds = 60;

  static const List<String> _categories = [
    'Kỹ thuật',
    'Thể lực',
    'Khởi động',
    'Phục hồi',
  ];

  static const List<int> _restOptions = [0, 30, 60, 90, 120];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final newDrill = DrillItem(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      category: _category,
      durationSeconds: _minutes * 60,
      restSeconds: _restSeconds,
      sets: _sets,
      description: _descController.text.trim(),
      iconName: _category == 'Thể lực'
          ? 'flash_on'
          : (_category == 'Khởi động'
              ? 'directions_run'
              : (_category == 'Phục hồi'
                  ? 'self_improvement'
                  : 'sports_soccer')),
    );

    Navigator.of(context).pop(newDrill);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'TẠO BÀI TẬP MỚI',
                    style: TextStyle(
                      color: Color(0xFFF8FAFC),
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleController,
                style: const TextStyle(color: Color(0xFFF8FAFC), fontSize: 14),
                decoration: InputDecoration(
                  labelText: 'Tên bài tập',
                  labelStyle: const TextStyle(color: Color(0xFF94A3B8)),
                  hintText: 'VD: Đá ma 5v2, Chạy biến tốc...',
                  hintStyle: const TextStyle(color: Color(0xFF64748B)),
                  filled: true,
                  fillColor: const Color(0xFF0A0E17),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF283856)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF283856)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF10B981),
                      width: 1.5,
                    ),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Vui lòng nhập tên bài tập';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              const Text(
                'Nhóm bài tập',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _categories.map((cat) {
                  final selected = cat == _category;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    onSelected: (_) => setState(() => _category = cat),
                    backgroundColor: const Color(0xFF0A0E17),
                    selectedColor: const Color(0xFF10B981),
                    labelStyle: TextStyle(
                      color: selected
                          ? const Color(0xFF000000)
                          : const Color(0xFFF8FAFC),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                    side: BorderSide(
                      color: selected
                          ? const Color(0xFF10B981)
                          : const Color(0xFF283856),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildStepper(
                      label: 'Phút / hiệp',
                      valueText: '$_minutes p',
                      onMinus: () {
                        if (_minutes > 1) setState(() => _minutes--);
                      },
                      onPlus: () {
                        if (_minutes < 90) setState(() => _minutes++);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStepper(
                      label: 'Số hiệp',
                      valueText: '$_sets hiệp',
                      onMinus: () {
                        if (_sets > 1) setState(() => _sets--);
                      },
                      onPlus: () {
                        if (_sets < 15) setState(() => _sets++);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Thời gian nghỉ giữa hiệp',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _restOptions.map((sec) {
                  final selected = sec == _restSeconds;
                  return ChoiceChip(
                    label: Text(sec == 0 ? 'Không nghỉ' : '${sec}s'),
                    selected: selected,
                    onSelected: (_) => setState(() => _restSeconds = sec),
                    backgroundColor: const Color(0xFF0A0E17),
                    selectedColor: const Color(0xFF38BDF8),
                    labelStyle: TextStyle(
                      color: selected
                          ? const Color(0xFF000000)
                          : const Color(0xFFF8FAFC),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                    side: BorderSide(
                      color: selected
                          ? const Color(0xFF38BDF8)
                          : const Color(0xFF283856),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descController,
                maxLines: 2,
                style: const TextStyle(color: Color(0xFFF8FAFC), fontSize: 13),
                decoration: InputDecoration(
                  labelText: 'Ghi chú / hướng dẫn (không bắt buộc)',
                  labelStyle: const TextStyle(color: Color(0xFF94A3B8)),
                  filled: true,
                  fillColor: const Color(0xFF0A0E17),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF283856)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF283856)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF10B981),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'THÊM VÀO DANH SÁCH',
                    style: TextStyle(
                      color: Color(0xFF000000),
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepper({
    required String label,
    required String valueText,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0E17),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF283856)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: onMinus,
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.remove_circle_outline,
                      color: Color(0xFF94A3B8), size: 22),
                ),
              ),
              Text(
                valueText,
                style: const TextStyle(
                  color: Color(0xFFF8FAFC),
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              InkWell(
                onTap: onPlus,
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.add_circle_outline,
                      color: Color(0xFF10B981), size: 22),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
