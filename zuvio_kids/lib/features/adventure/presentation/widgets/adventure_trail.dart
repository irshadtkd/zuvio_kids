import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/features/adventure/domain/entities/adventure_stop.dart';
import 'package:zuvio_kids/features/adventure/presentation/widgets/adventure_stop_button.dart';

/// The winding path with every step on it. Scrolls to the next step by itself.
/// Layer: Presentation Widget
class AdventureTrail extends StatefulWidget {
  const AdventureTrail({
    super.key,
    required this.starsByStop,
    required this.onStopTapped,
  });

  final Map<int, int> starsByStop;
  final ValueChanged<AdventureStop> onStopTapped;

  @override
  State<AdventureTrail> createState() => _AdventureTrailState();
}

class _AdventureTrailState extends State<AdventureTrail> {
  static const double _rowHeight = 150;

  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _showNextStop(isAnimated: false);
  }

  @override
  void didUpdateWidget(covariant AdventureTrail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.starsByStop != widget.starsByStop) {
      _showNextStop(isAnimated: true);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _showNextStop({required bool isAnimated}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final next = AdventurePath.nextStop(widget.starsByStop);
      final position = _scrollController.position;
      // Keeps the step just finished in view, above the next one
      final target = ((next.number - 2) * _rowHeight)
          .clamp(0.0, position.maxScrollExtent);
      if (isAnimated) {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeInOut,
        );
      } else {
        _scrollController.jumpTo(target);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final stops = AdventurePath.stops;
    final next = AdventurePath.nextStop(widget.starsByStop);

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.only(bottom: AppSizes.paddingXL),
      itemExtent: _rowHeight,
      itemCount: stops.length,
      itemBuilder: (context, index) {
        final stop = stops[index];
        final isOpen = AdventurePath.isOpen(stop, widget.starsByStop);
        final isDone = widget.starsByStop.containsKey(stop.number);

        return CustomPaint(
          painter: index == stops.length - 1
              ? null
              : _TrailPainter(
                  from: _sideOf(index),
                  to: _sideOf(index + 1),
                  stopSize: AdventureStopButton.size,
                  color: isDone ? AppColors.starYellow : AppColors.surface,
                ),
          child: Align(
            alignment: Alignment(_sideOf(index), 0),
            child: AdventureStopButton(
              stop: stop,
              stars: widget.starsByStop[stop.number] ?? 0,
              isOpen: isOpen,
              isNext: stop == next && !isDone,
              onTap: () => widget.onStopTapped(stop),
            ),
          ),
        );
      },
    );
  }

  /// Where a step sits, from -1 (left) to 1 (right).
  static double _sideOf(int index) => 0.62 * math.sin(index * math.pi / 2.5);
}

/// Dots that lead from one step down to the next.
class _TrailPainter extends CustomPainter {
  const _TrailPainter({
    required this.from,
    required this.to,
    required this.stopSize,
    required this.color,
  });

  static const double _dotRadius = 6;
  static const double _dotSpacing = 24;

  final double from;
  final double to;
  final double stopSize;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    double centerX(double side) =>
        size.width / 2 + side * (size.width - stopSize) / 2;

    final start = Offset(centerX(from), size.height / 2);
    final end = Offset(centerX(to), size.height * 1.5);
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(start.dx, size.height, end.dx, size.height, end.dx, end.dy);

    final paint = Paint()..color = color;
    for (final metric in path.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += _dotSpacing) {
        final dot = metric.getTangentForOffset(at);
        if (dot != null) canvas.drawCircle(dot.position, _dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TrailPainter oldDelegate) =>
      oldDelegate.from != from ||
      oldDelegate.to != to ||
      oldDelegate.stopSize != stopSize ||
      oldDelegate.color != color;
}
