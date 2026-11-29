import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'match_journal_screen.dart';
import 'analytics_screen.dart';
import 'profile_screen.dart';

/// Màn hình điều hướng chính (Main Navigation Shell - 4 Tab)
/// Thiết kế chuẩn UX Mobile Athletic cho Baller Discipline:
/// - Tab 1: Kỷ luật (Dashboard thói quen & phiên tập)
/// - Tab 2: Nhật ký (Match Journal & hiệu suất thi đấu)
/// - Tab 3: Thống kê (Analytics - Biểu đồ cột 7 ngày, Heatmap tháng, KPIs phong độ)
/// - Tab 4: Hồ sơ (Baller Profile cá nhân & Cài đặt thông báo nhắc lịch ra sân)
class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;
  final List<Widget>? testTabs;
  const MainNavigationScreen({
    super.key,
    this.initialIndex = 0,
    this.testTabs,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTabSelected(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E17),
      body: IndexedStack(
        index: _currentIndex,
        children: widget.testTabs ?? [
          // Tab 0: Kỷ luật bài tập
          DashboardScreen(onNavigateToTab: _onTabSelected),
          // Tab 1: Nhật ký trận đấu
          const MatchJournalScreen(),
          // Tab 2: Thống kê phong độ & Báo cáo thể lực (Tab riêng chuyên biệt)
          const AnalyticsScreen(),
          // Tab 3: Hồ sơ cầu thủ & Cài đặt
          ProfileScreen(onNavigateToTab: _onTabSelected),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          border: Border(
            top: BorderSide(
              color: const Color(0xFF10B981).withValues(alpha: 0.25),
              width: 1.0,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: NavigationBarTheme(
            data: NavigationBarThemeData(
              backgroundColor: Colors.transparent,
              indicatorColor: const Color(0xFF10B981).withValues(alpha: 0.18),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF10B981),
                    letterSpacing: 0.2,
                  );
                }
                return const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF64748B),
                );
              }),
              iconTheme: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const IconThemeData(
                    color: Color(0xFF10B981),
                    size: 24,
                  );
                }
                return const IconThemeData(
                  color: Color(0xFF64748B),
                  size: 22,
                );
              }),
            ),
            child: NavigationBar(
              height: 64,
              elevation: 0,
              selectedIndex: _currentIndex,
              onDestinationSelected: _onTabSelected,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.sports_soccer_outlined),
                  selectedIcon: Icon(Icons.sports_soccer),
                  label: 'Kỷ luật',
                  tooltip: 'Giáo án kỷ luật bài tập',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book_rounded),
                  label: 'Nhật ký',
                  tooltip: 'Nhật ký thi đấu & tập luyện',
                ),
                NavigationDestination(
                  icon: Icon(Icons.insights_outlined),
                  selectedIcon: Icon(Icons.insights_rounded),
                  label: 'Thống kê',
                  tooltip: 'Thống kê phong độ & Lưới nhiệt',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Hồ sơ',
                  tooltip: 'Hồ sơ cá nhân & Cài đặt',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
