import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zuvio_kids/core/constants/app_colors.dart';
import 'package:zuvio_kids/core/theme/app_theme_mode.dart';

/// Paints the scenery for one theme. [animation] runs from 0 to 1 and every
/// movement repeats a whole number of times, so the loop has no visible jump.
/// Layer: Core Widget
class KidScenePainter extends CustomPainter {
  const KidScenePainter({required this.mode, required this.animation})
      : super(repaint: animation);

  final AppThemeMode mode;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = animation.value;

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    switch (mode) {
      case AppThemeMode.sunnySky:
        _paintSunnySky(canvas, size, t);
      case AppThemeMode.candyCarnival:
        _paintCandyCarnival(canvas, size, t);
      case AppThemeMode.magicMeadow:
        _paintMagicMeadow(canvas, size, t);
      case AppThemeMode.oceanSplash:
        _paintOceanSplash(canvas, size, t);
      case AppThemeMode.starrySpace:
        _paintStarrySpace(canvas, size, t);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant KidScenePainter oldDelegate) =>
      oldDelegate.mode != mode || oldDelegate.animation != animation;
}

Paint _fill(Color color) => Paint()..color = color;

Paint _stroke(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;

void _oval(Canvas canvas, Offset c, double w, double h, Paint paint) {
  canvas.drawOval(Rect.fromCenter(center: c, width: w, height: h), paint);
}

// SCENES

/// Swings between -1 and 1, [times] times per loop.
double _wave(double t, num times, double phase) {
  return math.sin(t * times * 2 * math.pi + phase);
}

/// Travels from 0 to 1 and starts again, [times] times per loop.
double _travel(double t, num times, double start) {
  return (t * times + start) % 1;
}

/// One size step, so scenes look the same on phones, tablets and previews.
double _unit(Size size) {
  return size.shortestSide / 390;
}

void _hill(Canvas canvas, Size size, double top, double swell, Color color) {
  final w = size.width;
  final path = Path();
  path.moveTo(0, size.height);
  path.lineTo(0, top);
  path.quadraticBezierTo(w * 0.25, top - swell, w * 0.5, top);
  path.quadraticBezierTo(w * 0.75, top + swell, w, top);
  path.lineTo(w, size.height);
  path.close();
  canvas.drawPath(path, _fill(color));
}

void _cloud(Canvas canvas, Offset c, double r, Color color) {
  final paint = _fill(color);
  _oval(canvas, Offset(c.dx, c.dy + r * 0.45), r * 3.6, r * 1.1, paint);
  canvas.drawCircle(Offset(c.dx - r * 0.75, c.dy + r * 0.1), r * 0.7, paint);
  canvas.drawCircle(Offset(c.dx + r * 0.1, c.dy - r * 0.2), r, paint);
  canvas.drawCircle(Offset(c.dx + r * 0.95, c.dy + r * 0.15), r * 0.65, paint);
}

void _sun(Canvas canvas, Offset c, double r, double t) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.rotate(t * 2 * math.pi);
  final rays = _fill(AppColors.sceneSun.withValues(alpha: 0.55));
  for (var i = 0; i < 12; i++) {
    canvas.rotate(math.pi / 6);
    final ray = Path();
    ray.moveTo(-r * 0.18, -r * 1.12);
    ray.lineTo(0, -r * 1.55);
    ray.lineTo(r * 0.18, -r * 1.12);
    ray.close();
    canvas.drawPath(ray, rays);
  }
  canvas.restore();
  canvas.drawCircle(c, r, _fill(AppColors.sceneSun));
  canvas.drawCircle(c, r * 0.78, _fill(AppColors.sceneSunLight));
}

void _flower(Canvas canvas, Offset ground, double r, double sway, Color color) {
  final head = Offset(ground.dx + sway * r, ground.dy - r * 3.4);
  final stem = Path();
  stem.moveTo(ground.dx, ground.dy);
  stem.quadraticBezierTo(ground.dx, ground.dy - r * 2, head.dx, head.dy);
  canvas.drawPath(stem, _stroke(AppColors.sceneStem, r * 0.35));
  for (var i = 0; i < 5; i++) {
    final a = i * 2 * math.pi / 5 + sway * 0.3;
    canvas.drawCircle(
      Offset(head.dx + math.cos(a) * r * 0.8, head.dy + math.sin(a) * r * 0.8),
      r * 0.62,
      _fill(color),
    );
  }
  canvas.drawCircle(head, r * 0.55, _fill(AppColors.sceneSun));
}

void _balloon(Canvas canvas, Offset c, double r) {
  final rope = _stroke(AppColors.sceneWood, r * 0.07);
  canvas.drawLine(
    Offset(c.dx - r * 0.55, c.dy + r * 0.8),
    Offset(c.dx - r * 0.22, c.dy + r * 1.6),
    rope,
  );
  canvas.drawLine(
    Offset(c.dx + r * 0.55, c.dy + r * 0.8),
    Offset(c.dx + r * 0.22, c.dy + r * 1.6),
    rope,
  );
  _oval(canvas, c, r * 2, r * 2.2, _fill(AppColors.numberCoral));
  _oval(canvas, c, r * 1.25, r * 2.2, _fill(AppColors.sceneSun));
  _oval(canvas, c, r * 0.5, r * 2.2, _fill(AppColors.numberCoral));
  _oval(
    canvas,
    Offset(c.dx, c.dy + r * 1.75),
    r * 0.6,
    r * 0.45,
    _fill(AppColors.sceneWood),
  );
}

void _paintSunnySky(Canvas canvas, Size size, double t) {
  final w = size.width;
  final h = size.height;
  final u = _unit(size);

  _sun(canvas, Offset(w * 0.9, h * 0.13), 30 * u, t);

  // Rainbow, half hidden behind the hills
  final bands = [
    AppColors.numberCoral,
    AppColors.accent,
    AppColors.sceneSun,
    AppColors.kidGreen,
    AppColors.primaryLight,
    AppColors.cardLavender,
  ];
  for (var i = 0; i < bands.length; i++) {
    canvas.drawCircle(
      Offset(w * 0.3, h * 0.93),
      (190 - i * 13) * u,
      _stroke(bands[i].withValues(alpha: 0.38), 13 * u),
    );
  }

  final white = Colors.white.withValues(alpha: 0.8);
  _cloud(canvas, Offset(w * (_travel(t, 1, 0.1) * 1.6 - 0.3), h * 0.08), 24 * u, white);
  _cloud(canvas, Offset(w * (_travel(t, 1, 0.6) * 1.6 - 0.3), h * 0.3), 30 * u, white);
  _cloud(canvas, Offset(w * (_travel(t, 1, 0.35) * 1.6 - 0.3), h * 0.55), 20 * u, white);

  _balloon(
    canvas,
    Offset(w * 0.12 + _wave(t, 2, 0) * 10 * u, h * 0.42 + _wave(t, 5, 0) * 12 * u),
    24 * u,
  );

  _hill(canvas, size, h * 0.89, 34 * u, AppColors.sceneGrassLight);
  _hill(canvas, size, h * 0.94, -26 * u, AppColors.sceneGrass);

  final petals = [AppColors.cardPink, Colors.white, AppColors.cardLavender];
  for (var i = 0; i < 7; i++) {
    _flower(
      canvas,
      Offset(w * (0.06 + i * 0.147), h * (i % 2 == 0 ? 0.985 : 0.965)),
      6.5 * u,
      _wave(t, 10, i * 1.3) * 0.7,
      petals[i % 3],
    );
  }
}

void _lollipop(Canvas canvas, Offset ground, double r, double tilt, Color color) {
  canvas.save();
  canvas.translate(ground.dx, ground.dy);
  canvas.rotate(tilt);
  canvas.drawLine(Offset.zero, Offset(0, -r * 3), _stroke(Colors.white, r * 0.24));
  canvas.translate(0, -r * 3.4);
  canvas.drawCircle(Offset.zero, r, _fill(color));
  final swirl = Path();
  swirl.moveTo(0, 0);
  for (var i = 1; i <= 40; i++) {
    final a = i * 0.36;
    final d = r * 0.88 * i / 40;
    swirl.lineTo(math.cos(a) * d, math.sin(a) * d);
  }
  canvas.drawPath(swirl, _stroke(Colors.white.withValues(alpha: 0.85), r * 0.17));
  canvas.restore();
}

void _sweet(Canvas canvas, Offset c, double r, double turn, Color color) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.rotate(turn);
  final wrapper = Path();
  wrapper.moveTo(-r * 0.7, 0);
  wrapper.lineTo(-r * 1.9, -r * 0.75);
  wrapper.lineTo(-r * 1.9, r * 0.75);
  wrapper.close();
  wrapper.moveTo(r * 0.7, 0);
  wrapper.lineTo(r * 1.9, -r * 0.75);
  wrapper.lineTo(r * 1.9, r * 0.75);
  wrapper.close();
  canvas.drawPath(wrapper, _fill(color.withValues(alpha: 0.7)));
  canvas.drawCircle(Offset.zero, r, _fill(color));
  _oval(canvas, Offset.zero, r * 0.6, r * 1.95, _fill(Colors.white.withValues(alpha: 0.75)));
  canvas.restore();
}

void _paintCandyCarnival(Canvas canvas, Size size, double t) {
  final w = size.width;
  final h = size.height;
  final u = _unit(size);

  final fluff = Colors.white.withValues(alpha: 0.75);
  _cloud(canvas, Offset(w * (_travel(t, 1, 0.15) * 1.6 - 0.3), h * 0.1), 26 * u, fluff);
  _cloud(canvas, Offset(w * (_travel(t, 1, 0.65) * 1.6 - 0.3), h * 0.36), 32 * u, fluff);

  final flavours = [
    AppColors.candyCardPink,
    AppColors.candyCardYellow,
    AppColors.candyCardGreen,
    AppColors.candyCardPurple,
    AppColors.candyCardBlue,
  ];
  for (var i = 0; i < 6; i++) {
    _sweet(
      canvas,
      Offset(
        w * (i % 2 == 0 ? 0.07 : 0.93) + _wave(t, 3, i * 2.0) * 10 * u,
        h * (0.12 + i * 0.125) + _wave(t, 6, i * 1.1) * 10 * u,
      ),
      10 * u,
      _wave(t, 4, i * 1.7) * 0.6,
      flavours[i % 5],
    );
  }

  _hill(canvas, size, h * 0.89, 30 * u, AppColors.sceneIcingLight);
  final spots = [0.09, 0.3, 0.72, 0.92];
  for (var i = 0; i < 4; i++) {
    _lollipop(
      canvas,
      Offset(w * spots[i], h * 0.96),
      (i % 2 == 0 ? 21 : 16) * u,
      _wave(t, 8, i * 1.5) * 0.07,
      flavours[(i * 2) % 5],
    );
  }
  _hill(canvas, size, h * 0.95, -22 * u, AppColors.sceneIcing);
  for (var i = 0; i < 22; i++) {
    final x = w * ((i * 0.137 + 0.03) % 1);
    final y = h * (0.965 + (i % 4) * 0.01);
    canvas.drawLine(
      Offset(x, y),
      Offset(x + (i % 3 - 1) * 5 * u, y + 5 * u),
      _stroke(flavours[(i + 1) % 5], 3.4 * u),
    );
  }
}

void _butterfly(Canvas canvas, Offset c, double r, double flap, Color color) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.rotate(0.25);
  for (var side = -1; side <= 1; side += 2) {
    _oval(
      canvas,
      Offset(side * r * 0.62 * flap, -r * 0.35),
      r * 1.2 * flap,
      r * 1.35,
      _fill(color),
    );
    _oval(
      canvas,
      Offset(side * r * 0.5 * flap, r * 0.5),
      r * 0.9 * flap,
      r * 0.95,
      _fill(color.withValues(alpha: 0.8)),
    );
    canvas.drawCircle(
      Offset(side * r * 0.62 * flap, -r * 0.4),
      r * 0.2 * flap,
      _fill(Colors.white.withValues(alpha: 0.9)),
    );
  }
  _oval(canvas, Offset.zero, r * 0.26, r * 1.6, _fill(AppColors.navy));
  canvas.restore();
}

void _paintMagicMeadow(Canvas canvas, Size size, double t) {
  final w = size.width;
  final h = size.height;
  final u = _unit(size);

  _sun(canvas, Offset(w * 0.1, h * 0.14), 28 * u, t);
  final white = Colors.white.withValues(alpha: 0.75);
  _cloud(canvas, Offset(w * (_travel(t, 1, 0.4) * 1.6 - 0.3), h * 0.09), 24 * u, white);
  _cloud(canvas, Offset(w * (_travel(t, 1, 0.9) * 1.6 - 0.3), h * 0.33), 28 * u, white);

  _hill(canvas, size, h * 0.87, -34 * u, AppColors.sceneGrassLight);
  _hill(canvas, size, h * 0.92, 28 * u, AppColors.sceneGrass);

  final petals = [
    AppColors.meadowCardCoral,
    AppColors.meadowCardViolet,
    Colors.white,
    AppColors.meadowCardOrange,
  ];
  for (var i = 0; i < 11; i++) {
    _flower(
      canvas,
      Offset(w * (0.04 + i * 0.093), h * (0.96 + (i % 3) * 0.013)),
      (6 + (i % 3) * 1.6) * u,
      _wave(t, 10, i * 0.9) * 0.8,
      petals[i % 4],
    );
  }

  final wings = [
    AppColors.meadowCardViolet,
    AppColors.meadowCardOrange,
    AppColors.meadowCardSky,
    AppColors.meadowCardCoral,
  ];
  for (var i = 0; i < 5; i++) {
    final flap = 0.45 + 0.55 * _wave(t, 60, i * 1.0).abs();
    _butterfly(
      canvas,
      Offset(
        w * (i % 2 == 0 ? 0.1 : 0.9) + _wave(t, 2, i * 1.4) * 26 * u,
        h * (0.22 + i * 0.14) + _wave(t, 3, i * 2.1) * 22 * u,
      ),
      12 * u,
      flap,
      wings[i % 4],
    );
  }
}

void _fish(Canvas canvas, Offset c, double r, double dir, double wag, Color color) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.scale(dir, 1);
  final tail = Path();
  tail.moveTo(-r * 0.9, 0);
  tail.lineTo(-r * 1.9, -r * 0.7 + wag * r * 0.3);
  tail.lineTo(-r * 1.9, r * 0.7 + wag * r * 0.3);
  tail.close();
  canvas.drawPath(tail, _fill(color));
  _oval(canvas, Offset.zero, r * 2.4, r * 1.6, _fill(color));
  _oval(canvas, Offset(-r * 0.15, 0), r * 0.4, r * 1.35, _fill(Colors.white.withValues(alpha: 0.7)));
  canvas.drawCircle(Offset(r * 0.65, -r * 0.15), r * 0.24, _fill(Colors.white));
  canvas.drawCircle(Offset(r * 0.7, -r * 0.15), r * 0.13, _fill(AppColors.navy));
  canvas.restore();
}

void _paintOceanSplash(Canvas canvas, Size size, double t) {
  final w = size.width;
  final h = size.height;
  final u = _unit(size);

  // Soft light from the surface
  for (var i = 0; i < 4; i++) {
    final x = w * (0.1 + i * 0.27) + _wave(t, 2, i * 1.2) * 14 * u;
    final beam = Path();
    beam.moveTo(x, 0);
    beam.lineTo(x + 34 * u, 0);
    beam.lineTo(x + 90 * u, h);
    beam.lineTo(x - 10 * u, h);
    beam.close();
    canvas.drawPath(beam, _fill(Colors.white.withValues(alpha: 0.16)));
  }

  final colors = [
    AppColors.accent,
    AppColors.candyCardPink,
    AppColors.cardYellow,
    AppColors.cardLavender,
  ];
  for (var i = 0; i < 5; i++) {
    final way = _travel(t, 1 + i % 2, i * 0.23) * 1.4 - 0.2;
    final dir = i % 2 == 0 ? 1.0 : -1.0;
    _fish(
      canvas,
      Offset(
        w * (dir > 0 ? way : 1 - way),
        h * (0.14 + i * 0.155) + _wave(t, 5, i * 1.0) * 8 * u,
      ),
      (13 + i % 3 * 3) * u,
      dir,
      _wave(t, 40, i * 1.0),
      colors[i % 4],
    );
  }

  for (var i = 0; i < 12; i++) {
    final x = w * ((i * 0.217 + 0.05) % 1) + _wave(t, 4, i * 1.0) * 8 * u;
    final y = h * (1.05 - _travel(t, 2 + i % 2, i * 0.13) * 1.15);
    final r = (4 + i % 4 * 2.4) * u;
    canvas.drawCircle(Offset(x, y), r, _fill(Colors.white.withValues(alpha: 0.3)));
    canvas.drawCircle(Offset(x, y), r, _stroke(Colors.white.withValues(alpha: 0.8), 1.4 * u));
  }

  for (var i = 0; i < 8; i++) {
    final x = w * (0.04 + i * 0.132);
    final tall = (58 + i % 3 * 22) * u;
    final sway = _wave(t, 6, i * 0.8) * 13 * u;
    final weed = Path();
    weed.moveTo(x, h);
    weed.quadraticBezierTo(x - sway, h - tall * 0.6, x + sway, h - tall);
    canvas.drawPath(
      weed,
      _stroke(i % 2 == 0 ? AppColors.sceneSeaweed : AppColors.sceneSeaweedLight, 8 * u),
    );
  }
  _hill(canvas, size, h * 0.95, 14 * u, AppColors.sceneSand);
  for (var i = 0; i < 6; i++) {
    _oval(
      canvas,
      Offset(w * (0.1 + i * 0.17), h * (0.975 + i % 2 * 0.01)),
      9 * u,
      6 * u,
      _fill(colors[i % 4]),
    );
  }
}

void _sparkle(Canvas canvas, Offset c, double r, Color color) {
  final path = Path();
  path.moveTo(c.dx, c.dy - r);
  path.quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy);
  path.quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r);
  path.quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy);
  path.quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r);
  path.close();
  canvas.drawPath(path, _fill(color));
}

void _rocket(Canvas canvas, Offset c, double r, double flicker) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.rotate(math.pi / 3);
  final flame = Path();
  flame.moveTo(-r * 0.4, r * 1.2);
  flame.lineTo(0, r * (2.2 + flicker * 0.4));
  flame.lineTo(r * 0.4, r * 1.2);
  flame.close();
  canvas.drawPath(flame, _fill(AppColors.accent));
  final fins = Path();
  fins.moveTo(-r * 0.5, r * 0.3);
  fins.lineTo(-r * 1.15, r * 1.4);
  fins.lineTo(r * 1.15, r * 1.4);
  fins.lineTo(r * 0.5, r * 0.3);
  fins.close();
  canvas.drawPath(fins, _fill(AppColors.numberCoral));
  final body = Path();
  body.moveTo(0, -r * 1.8);
  body.quadraticBezierTo(r * 1.25, -r * 0.4, r * 0.55, r * 1.3);
  body.lineTo(-r * 0.55, r * 1.3);
  body.quadraticBezierTo(-r * 1.25, -r * 0.4, 0, -r * 1.8);
  body.close();
  canvas.drawPath(body, _fill(Colors.white));
  canvas.drawCircle(Offset(0, -r * 0.3), r * 0.42, _fill(AppColors.spacePrimary));
  canvas.drawCircle(Offset(0, -r * 0.3), r * 0.27, _fill(AppColors.primaryLight));
  canvas.restore();
}

void _paintStarrySpace(Canvas canvas, Size size, double t) {
  final w = size.width;
  final h = size.height;
  final u = _unit(size);

  for (var i = 0; i < 26; i++) {
    final glow = 0.5 + 0.5 * _wave(t, 8 + i % 5, i * 1.9);
    _sparkle(
      canvas,
      Offset(w * ((i * 0.618 + 0.04) % 1), h * ((i * i * 0.137 + 0.03) % 0.88)),
      (6 + i % 4 * 2) * u,
      (i % 3 == 0 ? AppColors.sceneSun : Colors.white)
          .withValues(alpha: 0.35 + 0.6 * glow),
    );
  }

  // Ringed planet
  final planet = Offset(w * 0.9, h * 0.24 + _wave(t, 3, 0) * 8 * u);
  canvas.drawCircle(planet, 25 * u, _fill(AppColors.cardPeach));
  _oval(canvas, Offset(planet.dx, planet.dy - 8 * u), 40 * u, 7 * u, _fill(AppColors.accentLight));
  canvas.save();
  canvas.translate(planet.dx, planet.dy);
  canvas.rotate(-0.35);
  _oval(canvas, Offset.zero, 82 * u, 20 * u, _stroke(AppColors.candyCardPink, 5 * u));
  canvas.restore();

  // Little blue planet
  final small = Offset(w * 0.08, h * 0.58 + _wave(t, 4, 2) * 9 * u);
  canvas.drawCircle(small, 17 * u, _fill(AppColors.primaryLight));
  _oval(canvas, Offset(small.dx - 4 * u, small.dy - 5 * u), 15 * u, 8 * u, _fill(AppColors.kidGreen));
  _oval(canvas, Offset(small.dx + 6 * u, small.dy + 6 * u), 11 * u, 7 * u, _fill(AppColors.kidGreen));

  final way = _travel(t, 2, 0.2);
  _rocket(
    canvas,
    Offset(w * (way * 1.5 - 0.25), h * (0.72 - way * 0.4)),
    15 * u,
    _wave(t, 90, 0),
  );

  _hill(canvas, size, h * 0.92, 20 * u, AppColors.sceneMoon);
  for (var i = 0; i < 7; i++) {
    final c = Offset(w * (0.07 + i * 0.148), h * (0.95 + i % 3 * 0.014));
    _oval(canvas, c, (26 + i % 3 * 8) * u, 9 * u, _fill(AppColors.sceneCrater));
  }
}
