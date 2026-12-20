import 'package:flutter/material.dart';
import '../models/tactical_marker.dart';
import 'pitch_painter.dart';

/// Bảng sân bóng 2D tương tác cho phép chạm chọn và kéo thả marker cầu thủ.
class InteractivePitchBoard extends StatelessWidget {
  final List<TacticalMarker> markers;
  final bool readOnly;
  final ValueChanged<TacticalMarker>? onMarkerTap;
  final ValueChanged<TacticalMarker>? onMarkerMoved;

  const InteractivePitchBoard({
    super.key,
    required this.markers,
    this.readOnly = false,
    this.onMarkerTap,
    this.onMarkerMoved,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          final chipSize = readOnly ? 26.0 : 38.0;

          return Stack(
            children: [
              const Positioned.fill(
                child: CustomPaint(painter: PitchPainter()),
              ),
              ...markers.map((marker) {
                final clamped = marker.clamped();
                final left = (clamped.x * width) - (chipSize / 2);
                final top = (clamped.y * height) - (chipSize / 2);

                return Positioned(
                  left: left.clamp(0.0, (width - chipSize).clamp(0.0, width)),
                  top: top.clamp(0.0, (height - chipSize).clamp(0.0, height)),
                  child: GestureDetector(
                    onTap: readOnly ? null : () => onMarkerTap?.call(clamped),
                    onPanUpdate: readOnly || width <= 0 || height <= 0
                        ? null
                        : (details) {
                            final next = clamped
                                .copyWith(
                                  x: clamped.x + (details.delta.dx / width),
                                  y: clamped.y + (details.delta.dy / height),
                                )
                                .clamped();
                            onMarkerMoved?.call(next);
                          },
                    child: _MarkerChip(
                      marker: clamped,
                      size: chipSize,
                      compact: readOnly,
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _MarkerChip extends StatelessWidget {
  final TacticalMarker marker;
  final double size;
  final bool compact;

  const _MarkerChip({
    required this.marker,
    required this.size,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final Color fillColor;
    final Color textColor;
    if (marker.isOpponent) {
      fillColor = const Color(0xFFEF4444);
      textColor = Colors.white;
    } else if (marker.isMe) {
      fillColor = const Color(0xFFF59E0B);
      textColor = Colors.black;
    } else {
      fillColor = const Color(0xFF10B981);
      textColor = Colors.black;
    }

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fillColor,
        shape: BoxShape.circle,
        border: Border.all(
          color: marker.isMe ? Colors.white : Colors.black.withValues(alpha: 0.4),
          width: marker.isMe ? 2.2 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Text(
            marker.label,
            style: TextStyle(
              color: textColor,
              fontSize: compact ? 8 : 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
