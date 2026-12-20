import '../models/player_context_summary.dart';

class _PositionPlan {
  final String technicalDrill;
  final String tacticalTip;
  final String safeDrill;

  const _PositionPlan({
    required this.technicalDrill,
    required this.tacticalTip,
    required this.safeDrill,
  });
}

/// Bộ phân tích chuyên môn bóng đá nội bộ chạy trực tiếp trên thiết bị (fallback an toàn).
class SmartCoachEngine {
  const SmartCoachEngine();

  static const Map<String, _PositionPlan> _positionPlans = {
    'Tiền đạo': _PositionPlan(
      technicalDrill:
          'Dứt điểm 1 chạm góc hẹp (15 quả chân thuận + 10 quả chân không thuận) và xoay người thoát kèm.',
      tacticalTip:
          'Tách khe giữa hai trung vệ đối phương trước khi tăng tốc nhận bóng ở 1/3 cuối sân.',
      safeDrill:
          'Cảm giác bóng tại chỗ, đỡ bước 1 vào hướng thuận và dứt điểm đặt lòng nhẹ không lấy đà dài.',
    ),
    'Tiền vệ': _PositionPlan(
      technicalDrill:
          'Chuyền bật tường 1-2 chạm kết hợp quan sát vai (scanning) trước khi chạm bóng (3 hiệp x 4 phút).',
      tacticalTip:
          'Luôn mở góc nhận bóng tam giác với hậu vệ và tiền đạo để tránh bị pressing quay lưng.',
      safeDrill:
          'Chuyền ngắn chuẩn xác cự ly 8-12m bằng hai chân và giữ nhịp chạm bóng nhẹ.',
    ),
    'Hậu vệ': _PositionPlan(
      technicalDrill:
          'Đọc hướng di chuyển tiền đạo, lùi giữ cự ly 1v1 và phát động bóng dài 25-30m chính xác.',
      tacticalTip:
          'Ưu tiên giữ trục dọc phòng ngự và bọc lót ngay khi đồng đội dâng cao biên.',
      safeDrill:
          'Chuyền triển khai bóng từ tuyến dưới và tập tư thế hạ trọng tâm tĩnh không bật nhảy.',
    ),
    'Thủ môn': _PositionPlan(
      technicalDrill:
          'Bắt dính bóng sệt/bổng theo nhịp ngắn và phát bóng sệt chuẩn lên tuyến tiền vệ.',
      tacticalTip:
          'Liên tục hô khẩu lệnh nhắc hàng thủ khép góc sút xa trước khi đối phương vung chân.',
      safeDrill:
          'Bắt bóng tại chỗ bằng tay kết hợp phản xạ chuyền bóng bằng chân ở cự ly gần.',
    ),
  };

  String generateReply(String question, PlayerContextSummary context) {
    final trimmed = question.trim();
    if (trimmed.isEmpty) {
      return 'Chào bạn! Tôi đang theo dõi hồ sơ vị trí ${context.position} của bạn. '
          'Bạn có thể hỏi tôi về giáo án hôm nay, phong độ gần đây, hồi phục hoặc chiến thuật sân đấu.';
    }

    final plan =
        _positionPlans[context.position] ?? _positionPlans['Tiền đạo']!;
    final q = _normalize(trimmed);
    final lines = <String>[];

    // Ưu tiên 1: Cảnh báo an toàn chấn thương
    if (context.hasActiveInjury) {
      final injuriesText = context.activeInjuries.join(', ');
      lines.add(
        '⚠️ Lưu ý an toàn: Bạn đang có chấn thương "$injuriesText". '
        'Hãy tránh chạy bứt tốc, đổi hướng gắt hoặc sút lực tối đa cho tới khi hết đau.',
      );
      lines.add('• Bài tập an toàn gợi ý (${context.position}): ${plan.safeDrill}');
      lines.add('• Khuyến nghị hồi phục: Chườm/giãn cơ nhẹ 15 phút và theo dõi mức độ đau sau tập.');
      return lines.join('\n');
    }

    // Ưu tiên 2: Cảnh báo thể trạng mệt mỏi / thiếu ngủ
    final isLowReadiness =
        context.readinessScore != null && context.readinessScore! <= 2;
    final isLowSleep = context.sleepHours != null && context.sleepHours! < 6.0;
    if (isLowReadiness || isLowSleep) {
      lines.add(
        '🔋 Nhắc thể trạng: Độ sẵn sàng (${context.readinessScore ?? '--'}/5) '
        'hoặc giấc ngủ (${context.sleepHours?.toStringAsFixed(1) ?? '--'}h) đang thấp, '
        'bạn nên giảm tải khối lượng tập 30–40% hôm nay.',
      );
      lines.add('• Giáo án nhẹ cho ${context.position}: ${plan.safeDrill}');
      lines.add('• Ưu tiên ngủ đủ 7.5–8h tối nay trước khi tập cường độ cao trở lại.');
      return lines.join('\n');
    }

    // Ưu tiên 3: Phân nhánh theo chủ đề câu hỏi
    if (q.contains('phong do') || q.contains('tran dau') || q.contains('danh gia')) {
      final ratingText = context.avgMatchRating != null
          ? context.avgMatchRating!.toStringAsFixed(1)
          : 'chưa có';
      lines.add(
        '📊 Tổng kết phong độ vị trí ${context.position}: '
        '${context.recentMatchesCount} trận gần đây đạt điểm TB $ratingText⭐ '
        '(${context.totalGoals} bàn, ${context.totalAssists} kiến tạo), '
        'đã tích lũy ${context.weeklyDrillMinutes} phút drill tuần này.',
      );
      lines.add('• Trọng tâm nâng cấp tiếp theo: ${plan.technicalDrill}');
      lines.add('• Mẹo thi đấu (${context.preferredFoot}): ${plan.tacticalTip}');
      return lines.join('\n');
    }

    if (q.contains('so do') || q.contains('chien thuat') || q.contains('vi tri')) {
      final formation = context.latestFormation ?? '7v7 2-3-1';
      lines.add(
        '🧭 Chiến thuật theo sơ đồ $formation cho vai trò ${context.position}:',
      );
      lines.add('• Di chuyển không bóng: ${plan.tacticalTip}');
      lines.add(
        '• Bổ trợ kỹ thuật (${context.preferredFoot}): ${plan.technicalDrill}',
      );
      return lines.join('\n');
    }

    if (q.contains('phuc hoi') || q.contains('the luc') || q.contains('chan thuong') || q.contains('ngu')) {
      final bmiStr =
          context.latestBmi != null ? context.latestBmi!.toStringAsFixed(1) : '--';
      lines.add(
        '💪 Thể trạng hiện tại: BMI $bmiStr • Sẵn sàng ${context.readinessScore ?? '--'}/5 '
        '• Giấc ngủ ${context.sleepHours?.toStringAsFixed(1) ?? '--'}h.',
      );
      lines.add('• Khối lượng phù hợp: 10 phút khởi động khớp + 20 phút nhịp tim ổn định + giãn cơ Foam Roller.');
      lines.add('• Bù nước điện giải đều trước và sau buổi tập.');
      return lines.join('\n');
    }

    // Mặc định: Gợi ý buổi tập hôm nay theo đúng vị trí & dữ liệu hiện tại
    lines.add(
      '⚽ Giáo án gợi ý hôm nay cho vị trí ${context.position} (${context.preferredFoot}):',
    );
    lines.add('• Bài tập chính: ${plan.technicalDrill}');
    lines.add('• Tư duy chiến thuật: ${plan.tacticalTip}');
    if (context.weeklyDrillMinutes < 90) {
      lines.add(
        '• Tiến độ tuần: Bạn mới tập ${context.weeklyDrillMinutes} phút drill — hãy mở Phiên tập thêm 20–30 phút hôm nay.',
      );
    }
    return lines.join('\n');
  }

  static String _normalize(String input) {
    const withAccents =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
    const withoutAccents =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
    final lower = input.toLowerCase();
    final buffer = StringBuffer();
    for (int i = 0; i < lower.length; i++) {
      final ch = lower[i];
      final idx = withAccents.indexOf(ch);
      buffer.write(idx != -1 ? withoutAccents[idx] : ch);
    }
    return buffer.toString();
  }
}
