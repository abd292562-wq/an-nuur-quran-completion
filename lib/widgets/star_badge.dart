import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import 'star_panel.dart';

/// Lambar ama xaraf ku dhex jira xiddigta sideed-geesle ee An-Nuur.
class StarBadge extends StatelessWidget {
  const StarBadge({
    super.key,
    required this.child,
    this.size = 46,
    this.color = AppColors.mintTint,
    this.outline,
  });

  final Widget child;
  final double size;
  final Color color;
  final Color? outline;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: StarPainter(color: color, outline: outline),
        child: SizedBox.square(
          dimension: size,
          child: Center(child: MediaQuery.withNoTextScaling(child: child)),
        ),
      );
}

class StarPainter extends CustomPainter {
  const StarPainter({required this.color, this.outline});

  final Color color;
  final Color? outline;

  @override
  void paint(Canvas canvas, Size size) {
    final path = starPath(size.center(Offset.zero), size.shortestSide / 2);
    canvas.drawPath(path, Paint()..color = color);
    if (outline case final o?) {
      canvas.drawPath(
        path,
        Paint()
          ..color = o
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(StarPainter old) => old.color != color || old.outline != outline;
}
