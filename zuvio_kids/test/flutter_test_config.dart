import 'dart:async';

import 'package:zuvio_kids/core/utils/kid_motion.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';

/// Runs before every test file. Stops endless decorative animations so that
/// `pumpAndSettle` can settle, and sound effects, which need a real device.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  KidMotion.loopsEnabled = false;
  KidSoundService.effectsEnabled = false;
  await testMain();
}
