import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_pop_in.dart';
import 'package:zuvio_kids/features/numbers/domain/entities/number_entity.dart';
import 'package:zuvio_kids/features/numbers/presentation/widgets/number_revision_tile.dart';

/// White board showing every number of a session together for counting.
/// Tiles shrink to fit the screen, and the board scrolls if they still don't.
/// Layer: Presentation Widget
class NumberRevisionBoard extends StatelessWidget {
  const NumberRevisionBoard({
    super.key,
    required this.numbers,
    required this.countedCount,
    required this.onNumberTapped,
  });

  static const int _phoneColumns = 3;
  static const int _wideColumns = 5;
  static const double _wideBoardWidth = 500;
  static const double _minTileSize = 80;

  final List<NumberEntity> numbers;

  /// How many numbers, from the start, have been counted so far.
  final int countedCount;

  /// Called with the position of the tapped number.
  final ValueChanged<int> onNumberTapped;

  @override
  Widget build(BuildContext context) {
    final isAllCounted = countedCount >= numbers.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusXL),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= _wideBoardWidth
              ? _wideColumns
              : _phoneColumns;
          final rows = (numbers.length / columns).ceil();
          const gap = AppSizes.gapS;

          final widthFit =
              (constraints.maxWidth - gap * (columns - 1)) / columns;
          final heightFit = (constraints.maxHeight - gap * (rows - 1)) / rows;
          final tileSize = math
              .min(widthFit, math.max(heightFit, _minTileSize))
              .floorToDouble();

          return Center(
            child: SingleChildScrollView(
              child: SizedBox(
                width: tileSize * columns + gap * (columns - 1),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (var i = 0; i < numbers.length; i++)
                      KidPopIn(
                        key: ValueKey(numbers[i].value),
                        index: i,
                        child: KidBounce(
                          child: NumberRevisionTile(
                            value: numbers[i].value,
                            size: tileSize,
                            isFaded: i < countedCount && !isAllCounted,
                            isNext: i == countedCount,
                            onTap: () => onNumberTapped(i),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
