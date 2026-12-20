import 'package:flutter/material.dart';
import '../models/body_metric_log.dart';
import '../services/body_injury_service.dart';

/// Mở bottom sheet thêm mới hoặc chỉnh sửa chỉ số cơ thể hàng ngày.
Future<bool?> showBodyMetricFormSheet(
  BuildContext context, {
  required String userId,
  required BodyInjuryService service,
  BodyMetricLog? existing,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF162032),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _BodyMetricFormSheet(
      userId: userId,
      service: service,
      existing: existing,
    ),
  );
}

class _BodyMetricFormSheet extends StatefulWidget {
  final String userId;
  final BodyInjuryService service;
  final BodyMetricLog? existing;

  const _BodyMetricFormSheet({
    required this.userId,
    required this.service,
    this.existing,
  });

  @override
  State<_BodyMetricFormSheet> createState() => _BodyMetricFormSheetState();
}

class _BodyMetricFormSheetState extends State<_BodyMetricFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _weightCtrl;
  late final TextEditingController _heightCtrl;
  late final TextEditingController _sleepCtrl;
  late final TextEditingController _noteCtrl;

  late DateTime _recordedDate;
  late int _readinessScore;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _weightCtrl = TextEditingController(
      text: ex != null ? ex.weightKg.toString() : '68',
    );
    _heightCtrl = TextEditingController(
      text: ex != null ? ex.heightCm.toString() : '175',
    );
    _sleepCtrl = TextEditingController(
      text: ex != null ? ex.sleepHours.toString() : '7.5',
    );
    _noteCtrl = TextEditingController(text: ex?.note ?? '');
    _recordedDate = ex?.recordedDate ?? DateTime.now();
    _readinessScore = ex?.readinessScore ?? 4;
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _sleepCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  BodyMetricLog _buildPreviewModel() {
    final w = double.tryParse(_weightCtrl.text.trim()) ?? 0;
    final h = double.tryParse(_heightCtrl.text.trim()) ?? 0;
    final s = double.tryParse(_sleepCtrl.text.trim()) ?? 7.5;
    return BodyMetricLog(
      id: widget.existing?.id,
      userId: widget.userId,
      recordedDate: _recordedDate,
      weightKg: w,
      heightCm: h,
      readinessScore: _readinessScore,
      sleepHours: s,
      note: _noteCtrl.text.trim(),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _recordedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null && mounted) {
      setState(() => _recordedDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await widget.service.saveMetric(_buildPreviewModel());
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể lưu chỉ số: $e'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = _buildPreviewModel();
    final bmiText = preview.bmi > 0 ? preview.bmi.toStringAsFixed(1) : '--';
    final dateText =
        '${_recordedDate.day.toString().padLeft(2, '0')}/${_recordedDate.month.toString().padLeft(2, '0')}/${_recordedDate.year}';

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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.existing == null
                        ? 'Ghi Chỉ Số Cơ Thể'
                        : 'Cập Nhật Chỉ Số',
                    style: const TextStyle(
                      color: Color(0xFFF8FAFC),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF10B981).withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      'BMI: $bmiText (${preview.bmiCategory})',
                      style: const TextStyle(
                        color: Color(0xFF10B981),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('metric_weight_field'),
                      controller: _weightCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(color: Colors.white),
                      decoration: _fieldDecoration('Cân nặng (kg)'),
                      onChanged: (_) => setState(() {}),
                      validator: (val) {
                        final w = double.tryParse((val ?? '').trim());
                        if (w == null || w < 25.0 || w > 200.0) {
                          return 'Cân nặng phải từ 25 đến 200 kg';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      key: const Key('metric_height_field'),
                      controller: _heightCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(color: Colors.white),
                      decoration: _fieldDecoration('Chiều cao (cm)'),
                      onChanged: (_) => setState(() {}),
                      validator: (val) {
                        final h = double.tryParse((val ?? '').trim());
                        if (h == null || h < 100.0 || h > 230.0) {
                          return 'Chiều cao phải từ 100 đến 230 cm';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('metric_sleep_field'),
                      controller: _sleepCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(color: Colors.white),
                      decoration: _fieldDecoration('Giờ ngủ (h)'),
                      validator: (val) {
                        final s = double.tryParse((val ?? '').trim());
                        if (s == null || s < 0.0 || s > 24.0) {
                          return 'Giờ ngủ phải từ 0 đến 24 giờ';
                        }
                        return null;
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
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(dateText),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Độ sẵn sàng ra sân (1 - 5)',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: List.generate(5, (index) {
                  final score = index + 1;
                  final selected = _readinessScore == score;
                  return ChoiceChip(
                    label: Text('$score'),
                    selected: selected,
                    selectedColor: const Color(0xFF10B981),
                    backgroundColor: const Color(0xFF0D1117),
                    labelStyle: TextStyle(
                      color: selected ? Colors.black : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) => setState(() => _readinessScore = score),
                  );
                }),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteCtrl,
                maxLines: 2,
                style: const TextStyle(color: Colors.white),
                decoration: _fieldDecoration('Ghi chú thể trạng (tùy chọn)'),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                key: const Key('metric_save_button'),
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
                  _saving ? 'Đang lưu...' : 'Lưu chỉ số cơ thể',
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
