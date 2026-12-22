import 'package:flutter/widgets.dart';

/// Decides whether endless decorative animations may run.
///
/// They stay still when the device asks for reduced motion, and in widget
/// tests, where an endless animation would stop `pumpAndSettle` from settling.
/// Layer: Core Utility
abstract final class KidMotion {
  /// Turned off by `test/flutter_test_config.dart`.
  static bool loopsEnabled = true;

  static bool isReduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static bool canLoop(BuildContext context) =>
      loopsEnabled && !isReduced(context);
}
