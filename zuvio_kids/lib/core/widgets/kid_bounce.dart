import 'package:flutter/widgets.dart';

/// Squishes its child while a finger is down, then springs it back.
/// Only watches the touch, so the child's own tap handling is unchanged.
/// Layer: Core Widget
class KidBounce extends StatefulWidget {
  const KidBounce({super.key, required this.child});

  final Widget child;

  @override
  State<KidBounce> createState() => _KidBounceState();
}

class _KidBounceState extends State<KidBounce> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    // The finger can lift after this widget has left the screen.
    if (mounted && _isPressed != value) setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _isPressed ? 0.92 : 1,
        duration: Duration(milliseconds: _isPressed ? 90 : 450),
        curve: _isPressed ? Curves.easeOut : Curves.elasticOut,
        child: widget.child,
      ),
    );
  }
}
