/// Chỉ số thể trạng và mức độ sẵn sàng của cầu thủ theo ngày.
class BodyMetricLog {
  final int? id;
  final String userId;
  final DateTime recordedDate;
  final double weightKg;
  final double heightCm;
  final int readinessScore;
  final double sleepHours;
  final String note;

  const BodyMetricLog({
    this.id,
    required this.userId,
    required this.recordedDate,
    required this.weightKg,
    required this.heightCm,
    this.readinessScore = 4,
    this.sleepHours = 7.5,
    this.note = '',
  });

  double get bmi {
    if (weightKg <= 0 || heightCm <= 0) return 0.0;
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }

  String get bmiCategory {
    final value = bmi;
    if (value <= 0) return 'Chưa xác định';
    if (value < 18.5) return 'Thiếu cân';
    if (value < 25.0) return 'Cân đối';
    if (value < 30.0) return 'Thừa cân';
    return 'Béo phì';
  }

  String get dateIso => _formatIso(recordedDate);

  String get dateLabel => _formatLabel(recordedDate);

  static String _formatIso(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static String _formatLabel(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final m = d.month.toString().padLeft(2, '0');
    final y = d.year.toString().padLeft(4, '0');
    return '$day/$m/$y';
  }

  factory BodyMetricLog.fromJson(Map<String, dynamic> json) {
    final rawDate = json['recorded_date']?.toString();
    return BodyMetricLog(
      id: (json['id'] as num?)?.toInt(),
      userId: json['user_id']?.toString() ?? '',
      recordedDate: rawDate == null
          ? DateTime.now()
          : (DateTime.tryParse(rawDate) ?? DateTime.now()),
      weightKg: (json['weight_kg'] as num?)?.toDouble() ?? 0.0,
      heightCm: (json['height_cm'] as num?)?.toDouble() ?? 0.0,
      readinessScore: (json['readiness_score'] as num?)?.toInt() ?? 4,
      sleepHours: (json['sleep_hours'] as num?)?.toDouble() ?? 7.5,
      note: json['note'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'recorded_date': dateIso,
      'weight_kg': weightKg,
      'height_cm': heightCm,
      'readiness_score': readinessScore,
      'sleep_hours': sleepHours,
      'note': note,
    };
  }

  BodyMetricLog copyWith({
    int? id,
    String? userId,
    DateTime? recordedDate,
    double? weightKg,
    double? heightCm,
    int? readinessScore,
    double? sleepHours,
    String? note,
  }) {
    return BodyMetricLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      recordedDate: recordedDate ?? this.recordedDate,
      weightKg: weightKg ?? this.weightKg,
      heightCm: heightCm ?? this.heightCm,
      readinessScore: readinessScore ?? this.readinessScore,
      sleepHours: sleepHours ?? this.sleepHours,
      note: note ?? this.note,
    );
  }
}
