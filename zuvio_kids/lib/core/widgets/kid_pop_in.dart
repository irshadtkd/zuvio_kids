import 'package:flutter/widgets.dart';
import 'package:zuvio_kids/core/utils/kid_motion.dart';

/// Pops its child onto the screen once. Give list items their [index] so they
/// arrive one after another.
/// Layer: Core Widget
class KidPopIn extends StatefulWidget {
  const KidPopIn({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  State<KidPopIn> createState() => _KidPopInState();
}

class _KidPopInState extends State<KidPopIn>
    with SingleTickerProviderStateMixin {
  static const int _popMs = 650;
  static const int _staggerMs = 70;
  static const int _maxStaggeredItems = 8;

  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _fade;
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();
    final delayMs = widget.index.clamp(0, _maxStaggeredItems) * _staggerMs;
    final totalMs = delayMs + _popMs;
    final start = delayMs / totalMs;

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    );
    _scale = Tween<double>(begin: 0.6, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(start, 1, curve: Curves.easeOutBack),
      ),
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, start + (1 - start) * 0.4),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasStarted) return;
    _hasStarted = true;
    if (KidMotion.isReduced(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}
