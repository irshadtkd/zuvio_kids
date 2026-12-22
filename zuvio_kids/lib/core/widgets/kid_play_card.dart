import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/utils/kid_voice_lines.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_idle.dart';
import 'package:zuvio_kids/core/widgets/kid_pop_in.dart';
import 'package:zuvio_kids/core/widgets/kid_shake.dart';

/// Adds playful motion to a session card: it pops in, squishes when touched,
/// breathes if it is the next one to play, and shakes and explains if it is
/// still locked.
/// Layer: Core Widget
class KidPlayCard extends StatefulWidget {
  const KidPlayCard({
    super.key,
    required this.index,
    required this.isLocked,
    required this.isCompleted,
    required this.child,
  });

  final int index;
  final bool isLocked;
  final bool isCompleted;
  final Widget child;

  @override
  State<KidPlayCard> createState() => _KidPlayCardState();
}

class _KidPlayCardState extends State<KidPlayCard> {
  int _lockedTaps = 0;

  void _onLockedTap() {
    setState(() => _lockedTaps++);
    KidSoundService.instance.playEffect(KidEffect.wrong);
    KidSoundService.instance.speak(KidVoiceLines.cardLocked);
  }

  @override
  Widget build(BuildContext context) {
    return KidPopIn(
      index: widget.index,
      child: KidIdle(
        enabled: !widget.isLocked && !widget.isCompleted,
        lift: 3,
        turn: 0,
        child: widget.isLocked
            ? GestureDetector(
                onTap: _onLockedTap,
                child: KidShake(trigger: _lockedTaps, child: widget.child),
              )
            : KidBounce(child: widget.child),
      ),
    );
  }
}
