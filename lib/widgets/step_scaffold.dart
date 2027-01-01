import 'package:material_ui/material_ui.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_motion.dart';
import '../core/theme/app_theme.dart';

/// Qaabka labada tallaabo ee dejinta casharka: cinwaan, horumar, nuxur iyo
/// ficilka hoose.
class StepScaffold extends StatelessWidget {
  const StepScaffold({
    super.key,
    required this.step,
    required this.title,
    this.trailing,
    required this.body,
    required this.bottom,
  });

  static const steps = 2;

  final int step;
  final String title;
  final Widget? trailing;
  final Widget body;
  final Widget bottom;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: S.back,
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(
              Theme.of(context).platform == TargetPlatform.iOS
                  ? Icons.arrow_back_ios_new_rounded
                  : Icons.arrow_back_rounded,
            ),
          ),
          titleSpacing: 4,
          title: Text(title),
          actions: [
            if (trailing case final t?) Padding(padding: const EdgeInsetsDirectional.only(end: 20), child: t),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(18),
            child: _Centered(child: _StepBar(step: step)),
          ),
        ),
        body: _Centered(child: body),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppTheme.panelRadius)),
            boxShadow: [BoxShadow(color: Color(0x1A123B36), blurRadius: 24, offset: Offset(0, -6))],
          ),
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 16),
            child: _Centered(
              heightFactor: 1,
              child: Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 0), child: bottom),
            ),
          ),
        ),
      );
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child, this.heightFactor});

  final Widget child;
  final double? heightFactor;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        heightFactor: heightFactor,
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: AppTheme.maxWidth), child: child),
      );
}

class _StepBar extends StatelessWidget {
  const _StepBar({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) => Semantics(
        label: S.step(step, StepScaffold.steps),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 12),
          child: Row(
            spacing: 6,
            children: [
              for (var i = 1; i <= StepScaffold.steps; i++)
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: SizedBox(
                      height: 4,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          const ColoredBox(color: AppColors.line),
                          if (i <= step)
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: i < step || AppMotion.reduced(context) ? 1 : 0, end: 1),
                              duration: AppMotion.slow,
                              curve: AppMotion.enter,
                              builder: (_, t, child) => FractionallySizedBox(
                                alignment: AlignmentDirectional.centerStart,
                                widthFactor: t,
                                child: child,
                              ),
                              child: const ColoredBox(color: AppColors.jade),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
}
