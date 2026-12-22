import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:zuvio_kids/core/constants/app_sizes.dart';

/// Enlarges the whole app on tablets and iPads, so text, buttons and artwork
/// grow with the screen instead of staying phone-sized. Phones are unchanged.
/// Layer: Core Widget
class KidScreenScaler extends StatelessWidget {
  const KidScreenScaler({super.key, required this.child});

  /// Screens are laid out as if the tablet were at least this big, which is
  /// enough room for every screen in both portrait and landscape.
  static const double _designWidth = 560;
  static const double _designHeight = 720;

  /// Shorter than this is a phone held sideways, not a tablet.
  static const double _minTabletHeight = 500;
  static const double _minScale = 0.75;
  static const double _maxScale = 2;

  final Widget child;

  /// How much a screen of [size] is enlarged.
  static double scaleFor(Size size) {
    final isTablet = size.width >= AppSizes.maxMobileWidth &&
        size.height >= _minTabletHeight;
    if (!isTablet) return 1;

    return math
        .min(size.width / _designWidth, size.height / _designHeight)
        .clamp(_minScale, _maxScale);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final scale = scaleFor(media.size);

    // The same widgets are used at every scale, so turning the device or
    // resizing a split-screen window never resets the lesson.
    return FittedBox(
      fit: BoxFit.fill,
      child: SizedBox.fromSize(
        size: media.size / scale,
        child: MediaQuery(
          data: media.copyWith(
            size: media.size / scale,
            devicePixelRatio: media.devicePixelRatio * scale,
            padding: media.padding / scale,
            viewPadding: media.viewPadding / scale,
            viewInsets: media.viewInsets / scale,
            systemGestureInsets: media.systemGestureInsets / scale,
          ),
          child: child,
        ),
      ),
    );
  }
}
