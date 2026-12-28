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
    this.peeksWhenScrolling = false,
  });

  /// How much of the next row shows when [peeksWhenScrolling] is set.
  static const double _peek = 0.35;

  final int columns;
  final double spacing;

  /// Tallest a tile may be, as a multiple of its width.
  final double maxAspectHeight;
  final double minTileHeight;
  final List<Widget> children;

  /// Lets part of the next row show whenever the grid has to scroll, so
  /// children can see that there is more.
  final bool peeksWhenScrolling;

  /// Height that shows some whole rows and a peek of the next one. Never below
  /// [minTileHeight].
  double _peekingHeight(double space) {
    final wholeRows =
        ((space - _peek * minTileHeight) / (minTileHeight + spacing)).floor();
    if (wholeRows < 1) return minTileHeight;
    return (space - spacing * wholeRows) / (wholeRows + _peek);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final rows = (children.length / columns).ceil();
        final tileWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        final fittedHeight =
            (constraints.maxHeight - spacing * (rows - 1)) / rows;
        final isScrolling = fittedHeight < minTileHeight;
        final tileHeight = math.min(
          tileWidth * maxAspectHeight,
          isScrolling && peeksWhenScrolling
              ? _peekingHeight(constraints.maxHeight)
              : math.max(fittedHeight, minTileHeight),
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
