const List<String> kInjuryBodyParts = [
  'Cổ chân',
  'Đầu gối',
  'Đùi sau',
  'Đùi trước',
  'Bắp chân',
  'Lưng/Hông',
  'Khác',
];

const List<String> kInjurySeverities = ['Nhẹ', 'Trung bình', 'Nặng'];

const List<String> kInjuryStatuses = ['Đang hồi phục', 'Đã hồi phục'];

/// Bản ghi chấn thương và quá trình hồi phục của cầu thủ.
class InjuryLog {
  final int? id;
  final String userId;
  final String title;
  final String bodyPart;
  final String severity;
  final String status;
  final DateTime injuredDate;
  final DateTime? recoveredDate;
  final String recoveryNote;

  const InjuryLog({
    this.id,
    required this.userId,
    required this.title,
    this.bodyPart = 'Cổ chân',
    this.severity = 'Nhẹ',
    this.status = 'Đang hồi phục',
    required this.injuredDate,
    this.recoveredDate,
    this.recoveryNote = '',
  });

  bool get isActive => status == 'Đang hồi phục';

  String get injuredDateIso => _isoDate(injuredDate);

  String get injuredDateLabel => _labelDate(injuredDate);

  String? get recoveredDateLabel =>
      recoveredDate != null ? _labelDate(recoveredDate!) : null;

  static String _isoDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static String _labelDate(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final m = d.month.toString().padLeft(2, '0');
    final y = d.year.toString().padLeft(4, '0');
    return '$day/$m/$y';
  }

  static List<InjuryLog> filterByStatus(List<InjuryLog> items, String filter) {
    if (filter == 'Tất cả') return List<InjuryLog>.from(items);
    return items.where((item) => item.status == filter).toList();
  }

  factory InjuryLog.fromJson(Map<String, dynamic> json) {
    final rawInjured = json['injured_date']?.toString();
    final rawRecovered = json['recovered_date']?.toString();
    return InjuryLog(
      id: (json['id'] as num?)?.toInt(),
      userId: json['user_id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      bodyPart: json['body_part'] as String? ?? 'Cổ chân',
      severity: json['severity'] as String? ?? 'Nhẹ',
      status: json['status'] as String? ?? 'Đang hồi phục',
      injuredDate: rawInjured == null
          ? DateTime.now()
          : (DateTime.tryParse(rawInjured) ?? DateTime.now()),
      recoveredDate:
          rawRecovered == null ? null : DateTime.tryParse(rawRecovered),
      recoveryNote: json['recovery_note'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'title': title,
      'body_part': bodyPart,
      'severity': severity,
      'status': status,
      'injured_date': injuredDateIso,
      'recovered_date':
          recoveredDate != null ? _isoDate(recoveredDate!) : null,
      'recovery_note': recoveryNote,
    };
  }

  InjuryLog copyWith({
    int? id,
    String? userId,
    String? title,
    String? bodyPart,
    String? severity,
    String? status,
    DateTime? injuredDate,
    DateTime? recoveredDate,
    bool clearRecoveredDate = false,
    String? recoveryNote,
  }) {
    return InjuryLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      bodyPart: bodyPart ?? this.bodyPart,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      injuredDate: injuredDate ?? this.injuredDate,
      recoveredDate:
          clearRecoveredDate ? null : (recoveredDate ?? this.recoveredDate),
      recoveryNote: recoveryNote ?? this.recoveryNote,
    );
  }
}
