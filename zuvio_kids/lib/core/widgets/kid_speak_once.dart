import 'package:flutter/widgets.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';

/// Says [voice] when it first appears and whenever it changes. Tapping [child]
/// says it again, so children who can't read are never stuck.
/// Layer: Core Widget
class KidSpeakOnce extends StatefulWidget {
  const KidSpeakOnce({super.key, required this.voice, required this.child});

  final String voice;
  final Widget child;

  @override
  State<KidSpeakOnce> createState() => _KidSpeakOnceState();
}

class _KidSpeakOnceState extends State<KidSpeakOnce> {
  @override
  void initState() {
    super.initState();
    _speakAfterFrame();
  }

  @override
  void didUpdateWidget(covariant KidSpeakOnce oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.voice != widget.voice) _speakAfterFrame();
  }

  void _speakAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _speak();
    });
  }

  void _speak() => KidSoundService.instance.speak(widget.voice);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: _speak, child: widget.child);
  }
}
