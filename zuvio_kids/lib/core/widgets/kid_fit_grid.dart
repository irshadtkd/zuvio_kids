import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Grid whose tiles shrink so that all of them fit on screen together. If they
/// would become shorter than [minTileHeight], the grid scrolls instead.
/// Layer: Core Widget
class KidFitGrid extends StatelessWidget {
  const KidFitGrid({
    super.key,
    required this.columns,
    required this.spacing,
    required this.maxAspectHeight,
    required this.minTileHeight,
    required this.children,
  });

  final int columns;
  final double spacing;

  /// Tallest a tile may be, as a multiple of its width.
  final double maxAspectHeight;
  final double minTileHeight;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final rows = (children.length / columns).ceil();
        final tileWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        final fittedHeight =
            (constraints.maxHeight - spacing * (rows - 1)) / rows;
        final tileHeight = math.min(
          tileWidth * maxAspectHeight,
          math.max(fittedHeight, minTileHeight),
        );

        return GridView(
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            mainAxisExtent: tileHeight,
          ),
          children: children,
        );
      },
    );
  }
}
