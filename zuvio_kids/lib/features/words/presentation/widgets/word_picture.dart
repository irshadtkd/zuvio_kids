import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/theme/app_text_styles.dart';

/// The picture of a word, drawn [size] big whatever the device's text size.
/// Layer: Presentation Widget
class WordPicture extends StatelessWidget {
  const WordPicture({super.key, required this.picture, required this.size});

  final String picture;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: FittedBox(
        // Pictures are named by the widgets that show them
        child: ExcludeSemantics(
          child: Text(
            picture,
            style: AppTextStyles.base.copyWith(fontSize: size * 0.8),
          ),
        ),
      ),
    );
  }
}
