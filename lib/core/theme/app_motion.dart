import 'package:material_ui/material_ui.dart';

/// Xawaaraha iyo qalooca dhaqdhaqaaqa app-ka oo dhan.
///
/// Dhammaan waa kuwo dhammaada (ma soo noqnoqdaan), waxayna ixtiraamaan
/// dejinta telefoonka ee "yaree dhaqdhaqaaqa".
abstract final class AppMotion {
  static const quick = Duration(milliseconds: 160);
  static const medium = Duration(milliseconds: 280);
  static const page = Duration(milliseconds: 360);
  static const slow = Duration(milliseconds: 520);

  /// Soo gelid: degdeg u bilow, si jilicsan u joogso.
  static const enter = Cubic(0.16, 1, 0.3, 1);
  static const standard = Curves.easeInOutCubicEmphasized;

  /// Xoogaa ka gudub oo soo noqo (astaamo guul ah).
  static const pop = Cubic(0.34, 1.4, 0.64, 1);

  static bool reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

/// Bogga cusub: xoogaa midig ka soo siibasho + soo ifid. Kii hore xoogaa buu
/// u baxaa bidix, si loo dareemo kala horreynta.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.page;

  @override
  Duration get reverseTransitionDuration => AppMotion.medium;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final fade = animation.drive(CurveTween(curve: const Interval(0, .7, curve: Curves.easeOut)));
    if (AppMotion.reduced(context)) return FadeTransition(opacity: fade, child: child);
    final curve = CurveTween(curve: AppMotion.enter);
    return SlideTransition(
      position: secondaryAnimation.drive(Tween(begin: Offset.zero, end: const Offset(-.06, 0)).chain(curve)),
      child: FadeTransition(
        opacity: fade,
        child: SlideTransition(
          position: animation.drive(Tween(begin: const Offset(.09, 0), end: Offset.zero).chain(curve)),
          child: child,
        ),
      ),
    );
  }
}
