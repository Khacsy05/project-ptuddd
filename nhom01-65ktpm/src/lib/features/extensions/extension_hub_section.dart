import 'package:flutter/material.dart';
import '../ai_coach/views/ai_coach_screen.dart';
import '../body_injury/views/body_injury_screen.dart';
import '../tactical_board/views/tactical_board_list_screen.dart';

/// Khu vực lối tắt các tính năng mở rộng gắn vào Hồ sơ Cầu thủ.
class ExtensionHubSection extends StatelessWidget {
  const ExtensionHubSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ExtensionShortcutCard(
          icon: Icons.health_and_safety_outlined,
          accentColor: const Color(0xFF10B981),
          title: 'Sổ Tay Thể Trạng & Chấn Thương',
          subtitle: 'Theo dõi BMI, độ sẵn sàng ra sân & quá trình hồi phục',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BodyInjuryScreen()),
            );
          },
        ),
        const SizedBox(height: 12),
        _ExtensionShortcutCard(
          icon: Icons.sports_soccer_outlined,
          accentColor: const Color(0xFFF59E0B),
          title: 'Bảng Chiến Thuật 2D',
          subtitle: 'Thiết lập sơ đồ sân 5/7/11, vị trí chạy chỗ & ghi chú',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const TacticalBoardListScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _ExtensionShortcutCard(
          icon: Icons.smart_toy_outlined,
          accentColor: const Color(0xFF38BDF8),
          title: 'Trợ Lý HLV Ảo (AI Coach)',
          subtitle: 'Tư vấn bài tập, hồi phục & chiến thuật từ dữ liệu của bạn',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AiCoachScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

class _ExtensionShortcutCard extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ExtensionShortcutCard({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF162235),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accentColor.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: accentColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: accentColor, size: 14),
          ],
        ),
      ),
    );
  }
}
