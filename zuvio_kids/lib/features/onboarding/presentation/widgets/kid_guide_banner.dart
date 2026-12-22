import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/widgets/kid_bounce.dart';
import 'package:zuvio_kids/core/widgets/kid_speak_once.dart';
import 'package:zuvio_kids/features/onboarding/presentation/widgets/kid_friend_bubble.dart';

/// A friend that reads the screen's instruction out loud when the screen
/// opens, and again whenever it is tapped.
/// Layer: Presentation Widget
class KidGuideBanner extends StatelessWidget {
  const KidGuideBanner({
    super.key,
    required this.friendAvatar,
    required this.text,
    required this.voice,
  });

  final String friendAvatar;

  /// Shown in the bubble.
  final String text;

  /// Said out loud.
  final String voice;

  @override
  Widget build(BuildContext context) {
    return KidSpeakOnce(
      voice: voice,
      child: KidBounce(
        child: KidFriendBubble(friendAvatar: friendAvatar, text: text),
      ),
    );
  }
}
