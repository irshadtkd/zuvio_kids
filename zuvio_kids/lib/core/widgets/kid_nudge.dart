import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:zuvio_kids/core/utils/kid_motion.dart';

/// Calls [onIdle] when the child has not touched [child] for a while, so the
/// voice can repeat the question. Gives up after [_maxNudges], until the next
/// touch, so it never nags.
/// Layer: Core Widget
class KidNudge extends StatefulWidget {
  const KidNudge({
    super.key,
    required this.onIdle,
    required this.child,
    this.enabled = true,
  });

  static const Duration _wait = Duration(seconds: 10);
  static const int _maxNudges = 2;

  final VoidCallback onIdle;
  final bool enabled;
  final Widget child;

  @override
  State<KidNudge> createState() => _KidNudgeState();
}

class _KidNudgeState extends State<KidNudge> {
  Timer? _timer;
  int _nudges = 0;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  @override
  void didUpdateWidget(covariant KidNudge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) _restart();
  }

  void _restart() {
    _nudges = 0;
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    if (!widget.enabled || !KidMotion.loopsEnabled) return;
    if (_nudges >= KidNudge._maxNudges) return;
    _timer = Timer(KidNudge._wait, _nudge);
  }

  void _nudge() {
    if (!mounted) return;
    _nudges++;
    // Stay quiet when another screen is on top or the app is in the background
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final isInFront = ModalRoute.of(context)?.isCurrent ?? true;
    final isAppOpen =
        lifecycle == null || lifecycle == AppLifecycleState.resumed;
    if (isInFront && isAppOpen) widget.onIdle();
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      // Never talk over a child whose finger is still busy
      onPointerDown: (_) => _timer?.cancel(),
      onPointerUp: (_) => _restart(),
      onPointerCancel: (_) => _restart(),
      child: widget.child,
    );
  }
}
