import 'package:flutter/material.dart';
import '../models/drill_item.dart';
import '../models/drill_presets.dart';
import '../services/drill_repository.dart';
import '../widgets/add_drill_sheet.dart';
import 'drill_history_screen.dart';
import 'drill_timer_screen.dart';

class DrillListScreen extends StatefulWidget {
  final ValueChanged<DrillItem>? onSelectDrill;
  final VoidCallback? onOpenHistory;

  const DrillListScreen({
    super.key,
    this.onSelectDrill,
    this.onOpenHistory,
  });

  @override
  State<DrillListScreen> createState() => _DrillListScreenState();
}

class _DrillListScreenState extends State<DrillListScreen> {
  String _selectedCategory = 'Tất cả';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'directions_run':
        return Icons.directions_run_rounded;
      case 'timeline':
        return Icons.timeline_rounded;
      case 'flash_on':
        return Icons.flash_on_rounded;
      case 'gps_fixed':
        return Icons.gps_fixed_rounded;
      case 'swap_horiz':
        return Icons.swap_horiz_rounded;
      case 'self_improvement':
        return Icons.self_improvement_rounded;
      case 'sports_soccer':
      default:
        return Icons.sports_soccer_rounded;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Khởi động':
        return const Color(0xFF38BDF8);
      case 'Thể lực':
        return const Color(0xFFF59E0B);
      case 'Phục hồi':
        return const Color(0xFFA855F7);
      case 'Kỹ thuật':
      default:
        return const Color(0xFF10B981);
    }
  }

  Future<void> _handleAddDrill() async {
    final created = await showAddDrillSheet(context);
    if (created == null || !mounted) return;

    setState(() {
      DrillRepository.addCustomDrill(created);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã thêm bài tập "${created.title}"'),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
  }

  void _handleDeleteDrill(DrillItem drill) {
    setState(() {
      DrillRepository.removeCustomDrill(drill.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã xóa bài tập "${drill.title}"'),
        backgroundColor: const Color(0xFF131D2E),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final drills = DrillRepository.filterDrills(
      category: _selectedCategory,
      query: _searchQuery,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF131C2E),
        foregroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        title: const Text(
          'BỘ ĐẾM PHIÊN TẬP',
          style: TextStyle(
            color: Color(0xFFF8FAFC),
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Lịch sử tập luyện',
            onPressed: widget.onOpenHistory ??
                () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DrillHistoryScreen(),
                    ),
                  );
                },
            icon: const Icon(
              Icons.history_rounded,
              color: Color(0xFF10B981),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF10B981),
        foregroundColor: const Color(0xFF000000),
        onPressed: _handleAddDrill,
        icon: const Icon(Icons.add),
        label: const Text(
          'TẠO BÀI TẬP',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              style: const TextStyle(color: Color(0xFFF8FAFC), fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Tìm kiếm theo tên bài tập...',
                hintStyle: const TextStyle(color: Color(0xFF64748B)),
                prefixIcon: const Icon(
                  Icons.search,
                  color: Color(0xFF94A3B8),
                  size: 20,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.clear,
                          color: Color(0xFF94A3B8),
                          size: 18,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: const Color(0xFF131D2E),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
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
          ),
          SizedBox(
            height: 54,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: DrillPresets.categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = DrillPresets.categories[index];
                final isSelected = category == _selectedCategory;

                return ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
                  backgroundColor: const Color(0xFF131D2E),
                  selectedColor: const Color(0xFF10B981),
                  labelStyle: TextStyle(
                    color: isSelected
                        ? const Color(0xFF000000)
                        : const Color(0xFFF8FAFC),
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                  side: BorderSide(
                    color: isSelected
                        ? const Color(0xFF10B981)
                        : const Color(0xFF283856),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: drills.isEmpty
                ? const Center(
                    child: Text(
                      'Không tìm thấy bài tập phù hợp',
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    itemCount: drills.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final drill = drills[index];
                      return _buildDrillCard(context, drill);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrillCard(BuildContext context, DrillItem drill) {
    final categoryColor = _getCategoryColor(drill.category);
    final isCustom = DrillRepository.isCustomDrill(drill.id);

    return Material(
      color: const Color(0xFF131D2E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF283856), width: 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          if (widget.onSelectDrill != null) {
            widget.onSelectDrill!(drill);
          } else {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => DrillTimerScreen(drill: drill),
              ),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: categoryColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getIconData(drill.iconName),
                      color: categoryColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          drill.title,
                          style: const TextStyle(
                            color: Color(0xFFF8FAFC),
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: categoryColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                drill.category,
                                style: TextStyle(
                                  color: categoryColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (isCustom) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF38BDF8)
                                      .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Tự tạo',
                                  style: TextStyle(
                                    color: Color(0xFF38BDF8),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (isCustom)
                    IconButton(
                      tooltip: 'Xóa bài tập',
                      onPressed: () => _handleDeleteDrill(drill),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFEF4444),
                        size: 22,
                      ),
                    ),
                  const Icon(
                    Icons.play_circle_fill_rounded,
                    color: Color(0xFF10B981),
                    size: 36,
                  ),
                ],
              ),
              if (drill.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  drill.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              const Divider(color: Color(0xFF233352), height: 1),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildMetaInfo(
                    Icons.timer_outlined,
                    '${drill.durationMinutes} phút/hiệp',
                  ),
                  _buildMetaInfo(
                    Icons.repeat_rounded,
                    '${drill.sets} hiệp',
                  ),
                  _buildMetaInfo(
                    Icons.pause_circle_outline_rounded,
                    drill.restSeconds > 0
                        ? 'Nghỉ ${drill.restSeconds}s'
                        : 'Không nghỉ',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetaInfo(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: const Color(0xFF94A3B8)),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFF8FAFC),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
