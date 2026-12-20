import 'package:flutter/material.dart';
import '../models/injury_log.dart';
import '../services/body_injury_service.dart';

/// Mở bottom sheet thêm mới hoặc chỉnh sửa nhật ký chấn thương.
Future<bool?> showInjuryFormSheet(
  BuildContext context, {
  required String userId,
  required BodyInjuryService service,
  InjuryLog? existing,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF162032),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _InjuryFormSheet(
      userId: userId,
      service: service,
      existing: existing,
    ),
  );
}

class _InjuryFormSheet extends StatefulWidget {
  final String userId;
  final BodyInjuryService service;
  final InjuryLog? existing;

  const _InjuryFormSheet({
    required this.userId,
    required this.service,
    this.existing,
  });

  @override
  State<_InjuryFormSheet> createState() => _InjuryFormSheetState();
}

class _InjuryFormSheetState extends State<_InjuryFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _noteCtrl;

  late String _bodyPart;
  late String _severity;
  late String _status;
  late DateTime _injuredDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _titleCtrl = TextEditingController(text: ex?.title ?? '');
    _noteCtrl = TextEditingController(text: ex?.recoveryNote ?? '');
    _bodyPart = kInjuryBodyParts.contains(ex?.bodyPart)
        ? ex!.bodyPart
        : kInjuryBodyParts.first;
    _severity = kInjurySeverities.contains(ex?.severity)
        ? ex!.severity
        : kInjurySeverities.first;
    _status = kInjuryStatuses.contains(ex?.status)
        ? ex!.status
        : kInjuryStatuses.first;
    _injuredDate = ex?.injuredDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _injuredDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null && mounted) {
      setState(() => _injuredDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final isRecovered = _status == 'Đã hồi phục';
      final payload = InjuryLog(
        id: widget.existing?.id,
        userId: widget.userId,
        title: _titleCtrl.text.trim(),
        bodyPart: _bodyPart,
        severity: _severity,
        status: _status,
        injuredDate: _injuredDate,
        recoveredDate: isRecovered
            ? (widget.existing?.recoveredDate ?? DateTime.now())
            : null,
        recoveryNote: _noteCtrl.text.trim(),
      );
      await widget.service.saveInjury(payload);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể lưu chấn thương: $e'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateText =
        '${_injuredDate.day.toString().padLeft(2, '0')}/${_injuredDate.month.toString().padLeft(2, '0')}/${_injuredDate.year}';

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing == null
                    ? 'Ghi Nhật Ký Chấn Thương'
                    : 'Cập Nhật Chấn Thương',
                style: const TextStyle(
                  color: Color(0xFFF8FAFC),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('injury_title_field'),
                controller: _titleCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: _fieldDecoration('Tên hoặc mô tả chấn thương'),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Vui lòng nhập tên chấn thương';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _bodyPart,
                      dropdownColor: const Color(0xFF0D1117),
                      style: const TextStyle(color: Colors.white),
                      decoration: _fieldDecoration('Vùng cơ thể'),
                      items: kInjuryBodyParts
                          .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _bodyPart = val);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF38BDF8),
                        side: const BorderSide(color: Color(0xFF334155)),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.event, size: 16),
                      label: Text(dateText),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Mức độ',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: kInjurySeverities.map((sev) {
                  final selected = _severity == sev;
                  return ChoiceChip(
                    label: Text(sev),
                    selected: selected,
                    selectedColor: const Color(0xFFF59E0B),
                    backgroundColor: const Color(0xFF0D1117),
                    labelStyle: TextStyle(
                      color: selected ? Colors.black : Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _severity = sev),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              const Text(
                'Trạng thái',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: kInjuryStatuses.map((st) {
                  final selected = _status == st;
                  return ChoiceChip(
                    label: Text(st),
                    selected: selected,
                    selectedColor: st == 'Đã hồi phục'
                        ? const Color(0xFF10B981)
                        : const Color(0xFFEF4444),
                    backgroundColor: const Color(0xFF0D1117),
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : const Color(0xFFCBD5E1),
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _status = st),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteCtrl,
                maxLines: 2,
                style: const TextStyle(color: Colors.white),
                decoration: _fieldDecoration('Ghi chú điều trị / phục hồi'),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                key: const Key('injury_save_button'),
                onPressed: _saving ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _saving ? 'Đang lưu...' : 'Lưu chấn thương',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
      filled: true,
      fillColor: const Color(0xFF0D1117),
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
        borderSide: const BorderSide(color: Color(0xFF10B981)),
      ),
    );
  }
}
