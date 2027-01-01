import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_motion.dart';
import '../core/theme/app_theme.dart';

/// Xiddigta sideed-geesle ee ku taal astaanta An-Nuur: laba afargees oo mid
/// 45° loo wareejiyay.
Path starPath(Offset c, double r) {
  // Meesha dhinacyada labada afargees iska gooyaan.
  final inner = r * math.cos(math.pi / 4) / math.cos(math.pi / 8);
  final p = Path();
  for (var i = 0; i < 16; i++) {
    final a = i * math.pi / 8 - math.pi / 2;
    final d = i.isEven ? r : inner;
    final o = c + Offset(math.cos(a), math.sin(a)) * d;
    i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
  }
  return p..close();
}

/// Panel madow oo leh naqshad xiddigo ah (girih) oo xariiqyadeedu midig ka
/// soo baxayaan marka bogga la furo. Halka ugu weyn ee bog kasta.
class StarPanel extends StatelessWidget {
  const StarPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.radius = AppTheme.panelRadius,
    this.star = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// Xiddig weyn oo buuxda geeska kore.
  final bool star;

  @override
  Widget build(BuildContext context) {
    final still = AppMotion.reduced(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.deep,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(color: Color(0x33123B36), blurRadius: 28, offset: Offset(0, 14)),
        ],
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 1100),
        curve: Curves.easeOutCubic,
        builder: (_, t, child) => CustomPaint(
          painter: GirihPainter(t, star: star, rtl: Directionality.of(context) == TextDirection.rtl),
          child: child,
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class GirihPainter extends CustomPainter {
  const GirihPainter(this.t, {this.star = false, this.rtl = false});

  final double t;
  final bool star;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    // Shabaqa xiddigaha: geeska midig ee kore ayuu ku xooggan yahay, bidixna
    // wuu ku libdhaa si qoraalku u cadhaato.
    const cell = 46.0;
    const r = cell * .5;
    final origin = Offset(size.width - cell * .86, cell * .86);
    final reach = math.max(size.width * .62, 220.0);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeJoin = StrokeJoin.round;
    final cols = (reach / cell).ceil() + 1;
    final rows = (size.height / cell).ceil() + 1;
    for (var y = -1; y < rows; y++) {
      for (var x = -1; x < cols; x++) {
        final c = origin + Offset(-x * cell, y * cell);
        final d = (c - origin).distance / reach;
        if (d >= 1) continue;
        // Mowjad ka timaadda geeska: xiddig kasta way kortaa.
        final g = ((t * 1.7) - d * .9).clamp(0.0, 1.0);
        if (g == 0) continue;
        line.color = AppColors.mint.withValues(alpha: .22 * (1 - d) * g);
        canvas.drawPath(starPath(c, r * (.55 + .45 * g)), line);
        // Isku xirka: dheeman yar oo u dhexeeya afarta xiddigood.
        final m = c + const Offset(-cell / 2, cell / 2);
        final k = r * .42 * g;
        canvas.drawPath(
          Path()
            ..moveTo(m.dx, m.dy - k)
            ..lineTo(m.dx + k, m.dy)
            ..lineTo(m.dx, m.dy + k)
            ..lineTo(m.dx - k, m.dy)
            ..close(),
          line,
        );
      }
    }
    if (star) {
      final g = AppMotion.pop.transform(((t - .15) / .85).clamp(0.0, 1.0));
      canvas
        ..save()
        ..translate(origin.dx, origin.dy)
        ..rotate((1 - t) * -math.pi / 2);
      canvas.drawPath(starPath(Offset.zero, r * .88 * g), Paint()..color = AppColors.mint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(GirihPainter old) => old.t != t || old.star != star || old.rtl != rtl;
}
