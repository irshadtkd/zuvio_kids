import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Keeps a tracing canvas from stretching sideways on wide screens, so letters
/// and numbers keep their proper shape.
/// Layer: Core Widget
class KidTracingArea extends StatelessWidget {
  const KidTracingArea({super.key, required this.child});

  static const double _maxWidthPerHeight = 1.1;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        return Center(
          child: SizedBox(
            width: math.min(constraints.maxWidth, height * _maxWidthPerHeight),
            height: height,
            child: child,
          ),
        );
      },
    );
  }
}
