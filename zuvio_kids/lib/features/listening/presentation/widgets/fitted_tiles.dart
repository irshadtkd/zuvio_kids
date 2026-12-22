import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';

/// Lays out [count] square tiles as large as the space allows, picking the
/// number of columns that makes them biggest.
/// Layer: Presentation Widget
class FittedTiles extends StatelessWidget {
  const FittedTiles({
    super.key,
    required this.count,
    required this.maxTileSize,
    required this.tileBuilder,
  });

  static const double _spacing = AppSizes.gapM;

  final int count;
  final double maxTileSize;
  final Widget Function(int index, double size) tileBuilder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        var tileSize = 0.0;
        var columns = 1;
        for (var c = 1; c <= count; c++) {
          final size = _tileSize(constraints.biggest, c);
          if (size > tileSize) {
            tileSize = size;
            columns = c;
          }
        }

        return Center(
          child: SizedBox(
            width: tileSize * columns + _spacing * (columns - 1),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: _spacing,
              runSpacing: _spacing,
              children: [
                for (var i = 0; i < count; i++)
                  SizedBox.square(
                    dimension: tileSize,
                    child: tileBuilder(i, tileSize),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Whole pixels, so rounding can never push a tile onto the next row.
  double _tileSize(Size space, int columns) {
    final rows = (count / columns).ceil();
    final width = (space.width - _spacing * (columns - 1)) / columns;
    final height = (space.height - _spacing * (rows - 1)) / rows;
    return math.min(maxTileSize, math.min(width, height)).floorToDouble();
  }
}
