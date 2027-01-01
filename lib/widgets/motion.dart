import 'package:material_ui/material_ui.dart';

import '../core/theme/app_motion.dart';

/// Shay soo gelaya: xoogaa hoos ka soo kacaya + soo ifaya, mid mid u kala
/// horreeya ([index]). Hal mar buu dhacaa, kadib wuu joogsadaa.
///
/// Liiska marka la rogo (scroll) dib uma dhaco: shayga waa la hayaa (keep
/// alive). Kuwa ka dambeeya [_animated] isla markiiba way muuqdaan.
class Reveal extends StatefulWidget {
  const Reveal({super.key, this.index = 0, required this.child});

  final int index;
  final Widget child;

  static const _animated = 8;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  static const _step = 45;
  static const _length = 460;

  AnimationController? _c;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;

  @override
  bool get wantKeepAlive => widget.index < Reveal._animated;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c != null || widget.index >= Reveal._animated || AppMotion.reduced(context)) return;
    final delay = widget.index * _step;
    final total = delay + _length;
    final c = _c = AnimationController(vsync: this, duration: Duration(milliseconds: total));
    final start = delay / total;
    _opacity = c.drive(CurveTween(curve: Interval(start, start + (1 - start) * .6, curve: Curves.easeOut)));
    _slide = c.drive(
      Tween(begin: const Offset(0, 22), end: Offset.zero)
          .chain(CurveTween(curve: Interval(start, 1, curve: AppMotion.enter))),
    );
    c.forward();
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_c == null) return widget.child;
    return FadeTransition(
      opacity: _opacity,
      alwaysIncludeSemantics: true,
      child: AnimatedBuilder(
        animation: _slide,
        builder: (_, child) => Transform.translate(offset: _slide.value, child: child),
        child: widget.child,
      ),
    );
  }
}

/// Shay la taabto: xoogaa wuu yaraadaa marka farta la dul saaro.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.enabled = true, this.scale = .975});

  final Widget child;
  final bool enabled;
  final double scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || AppMotion.reduced(context)) return widget.child;
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: _down ? AppMotion.quick : AppMotion.medium,
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
