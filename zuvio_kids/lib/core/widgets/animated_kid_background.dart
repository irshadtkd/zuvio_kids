import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/utils/kid_motion.dart';
import 'package:zuvio_kids/core/widgets/kid_scene_painter.dart';

/// Living picture-book background that matches the chosen theme: a sunny sky,
/// a candy land, a meadow, an ocean or outer space.
/// Layer: Core Reusable Widget
class AnimatedKidBackground extends StatefulWidget {
  const AnimatedKidBackground({
    super.key,
    required this.child,
    this.maxContentWidth = AppSizes.maxContentWidth,
  });

  final Widget child;

  /// Content is centred and kept no wider than this; the scenery always fills
  /// the screen.
  final double maxContentWidth;

  @override
  State<AnimatedKidBackground> createState() => _AnimatedKidBackgroundState();
}

class _AnimatedKidBackgroundState extends State<AnimatedKidBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (KidMotion.canLoop(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.themePalette;
    final sky = palette.scaffoldBackground;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [sky, Color.lerp(sky, Colors.white, 0.55)!],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: KidScenePainter(
                mode: palette.mode,
                animation: _controller,
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: widget.maxContentWidth),
              child: SizedBox.expand(child: widget.child),
            ),
          ),
        ],
      ),
    );
  }
}
