import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_motion.dart';

/// Astaanta oo nool: buuggu wuu furmayaa, kadib xiddigtu (nuurku) way ka soo
/// baxaysaa. Isla qaababka `brand/logo_mark.svg`: hal mar ayuu dhacaa.
class AnimatedMark extends StatelessWidget {
  const AnimatedMark({super.key, this.size = 132, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'An-Nuur',
        image: true,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: AppMotion.reduced(context) ? 1 : 0, end: 1),
          duration: const Duration(milliseconds: 1150),
          builder: (_, t, _) => CustomPaint(size: Size.square(size), painter: _MarkPainter(t, onDark)),
        ),
      );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.t, this.onDark);

  final double t;
  final bool onDark;

  static double _part(double t, double from, double to, Curve c) =>
      c.transform(((t - from) / (to - from)).clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 120)
      ..translate(0, 4);
    final open = _part(t, 0, .62, AppMotion.enter);
    final shown = _part(t, 0, .22, Curves.easeOut);
    final base = _part(t, .12, .6, Curves.easeOut);
    final star = _part(t, .42, 1, AppMotion.pop);
    final paint = Paint();

    // Jaldiga hoose.
    paint.color = (onDark ? AppColors.jade : AppColors.mint).withValues(alpha: base);
    canvas.drawPath(
      Path()
        ..moveTo(60, 108)
        ..cubicTo(48, 100, 30, 97, 8, 99)
        ..lineTo(8, 54)
        ..lineTo(12, 54)
        ..lineTo(12, 95)
        ..cubicTo(30, 93, 46, 96, 57.5, 104)
        ..lineTo(62.5, 104)
        ..cubicTo(74, 96, 90, 93, 108, 95)
        ..lineTo(108, 54)
        ..lineTo(112, 54)
        ..lineTo(112, 99)
        ..cubicTo(90, 97, 72, 100, 60, 108)
        ..close(),
      paint,
    );

    // Labada bog: laf-dhabarta (x = 60) ayay ka furmaan.
    void page(double dir, Color color) {
      canvas
        ..save()
        ..translate(60, 0)
        ..scale(dir * (.35 + .65 * open), 1);
      canvas.drawPath(
        Path()
          ..moveTo(3, 100)
          ..cubicTo(14, 92, 29, 89, 45, 91)
          ..lineTo(45, 48)
          ..cubicTo(29, 46, 14, 49, 3, 58)
          ..close(),
        Paint()..color = color.withValues(alpha: shown),
      );
      canvas.restore();
    }

    page(-1, onDark ? AppColors.mist : AppColors.deep);
    page(1, onDark ? AppColors.mint : AppColors.jade);

    // Nuurka: xiddigtu buugga ayay ka soo kacdaa.
    if (star > 0) {
      canvas
        ..save()
        ..translate(60, 20 + 26 * (1 - star))
        ..rotate((1 - star) * -math.pi / 2)
        ..scale(star);
      paint.color = onDark ? AppColors.mint : AppColors.jade;
      final sq = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 22, height: 22), const Radius.circular(2));
      canvas
        ..drawRRect(sq, paint)
        ..rotate(math.pi / 4)
        ..drawRRect(sq, paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.t != t || old.onDark != onDark;
}
