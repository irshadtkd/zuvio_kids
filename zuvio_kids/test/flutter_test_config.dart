import 'dart:async';

import 'package:zuvio_kids/core/utils/kid_motion.dart';

/// Runs before every test file. Stops endless decorative animations so that
/// `pumpAndSettle` can settle.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  KidMotion.loopsEnabled = false;
  await testMain();
}
