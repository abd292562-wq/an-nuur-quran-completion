import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../audio/problem.dart';
import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_motion.dart';
import '../core/theme/app_theme.dart';
import '../data/reciters.dart';
import '../models/lesson.dart';
import '../player/lesson_timing.dart';
import '../player/play_sequence.dart';
import '../player/player_controller.dart';
import '../widgets/ayah_page.dart';
import '../widgets/confirm.dart';
import '../widgets/motion.dart';
import '../widgets/star_badge.dart';
import '../widgets/star_panel.dart';

/// Player-ka (§6.6) iyo fariinta dhammaystirka (§6.7).
class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  static Route<void> route() => MaterialPageRoute<void>(builder: (_) => const PlayerScreen());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lesson = ref.watch(playerProvider.select((s) => s.lesson));
    final finished = ref.watch(playerProvider.select((s) => s.finished));
    return PopScope(
      // Casharka dhammaaday marka laga baxo wax sii socda ma jiro.
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && ref.read(playerProvider).finished) ref.read(playerProvider.notifier).close();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: AppColors.deep,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: AppColors.deep,
          body: TweenAnimationBuilder<double>(
            tween: Tween(begin: AppMotion.reduced(context) ? 1 : 0, end: 1),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.easeOutCubic,
            builder: (_, t, child) => CustomPaint(painter: GirihPainter(t), child: child),
            child: SafeArea(
              minimum: const EdgeInsets.only(bottom: 14),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: AnimatedSwitcher(
                    duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.slow,
                    child: lesson == null
                        ? const SizedBox.expand()
                        : finished
                            ? _Finished(lesson: lesson)
                            : _Player(lesson: lesson),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Player extends ConsumerWidget {
  const _Player({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Casharka waa la xiri karaa iyadoo shaashaddani weli sii baxayso (mini player-ka).
    final ayah = ref.watch(playerProvider.select((s) => s.hasLesson ? s.sequence.ayahAt(s.index) : lesson.start));
    final problem = ref.watch(playerProvider.select((s) => s.problem));
    final page = AyahPage(surah: lesson.surahNumber, ayah: ayah);
    final controls = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (problem == null) _Counters(lesson: lesson) else _ProblemCard(problem: problem),
        const SizedBox(height: 14),
        _Timeline(lesson: lesson),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        // Taleefan jiifa: aayadda bidix, badhamada midig.
        if (box.maxWidth > box.maxHeight && box.maxHeight < 600) {
          return Column(
            children: [
              _TopBar(lesson: lesson),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: Padding(padding: const EdgeInsets.fromLTRB(20, 0, 10, 0), child: page)),
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(10, 0, 20, 0), child: controls),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  _TopBar(lesson: lesson),
                  Expanded(
                    // Dhererka ugu yar; meesha kale ee bannaan oo dhan ayay qaadataa.
                    child: SizedBox(
                      width: double.infinity,
                      height: 230,
                      child: Padding(padding: const EdgeInsets.fromLTRB(18, 6, 18, 0), child: page),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppTheme.maxWidth),
                      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 22), child: controls),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
        child: Row(
          children: [
            IconButton(
              tooltip: S.closePlayer,
              color: Colors.white,
              iconSize: 30,
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
            ),
            Expanded(
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: Column(
                  children: [
                    Semantics(
                      header: true,
                      label: lesson.surah.name,
                      excludeSemantics: true,
                      child: Text(
                        'سورة ${lesson.surah.arabic}',
                        textDirection: TextDirection.rtl,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.arabic(size: 25, color: Colors.white, height: 1.4),
                      ),
                    ),
                    Text(
                      Reciter.arabicName,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: AppTheme.arabic(size: 16.5, color: AppColors.mintSoft, weight: FontWeight.w400, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: S.restart,
              color: Colors.white,
              iconSize: 25,
              onPressed: () async {
                final yes = await confirm(
                  context,
                  title: S.restartTitle,
                  body: S.restartBody,
                  action: S.restart,
                );
                if (yes) await ref.read(playerProvider.notifier).replay();
              },
              icon: const Icon(Icons.replay_rounded),
            ),
          ],
        ),
      );
}

/// Labada tiro ee ku celcelinta: jeerka aayadda iyo wareegga casharka.
class _Counters extends ConsumerWidget {
  const _Counters({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final point = ref.watch(playerProvider.select((s) => s.hasLesson ? s.point : PlaySequence(lesson).at(0)));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        Expanded(child: _Counter(label: S.ayahCounter, value: point.ayahRepeat, total: lesson.ayahRepeat)),
        Expanded(child: _Counter(label: S.roundCounter, value: point.round, total: lesson.lessonRepeat)),
      ],
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.label, required this.value, required this.total});

  final String label;
  final int value;
  final int total;

  /// Ilaa intan xiddig kasta waa hal jeer; ka badan waa xariiq.
  static const _maxStars = 10;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$label ${S.of(value, total)}',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 13),
          decoration: BoxDecoration(
            color: const Color(0x1FA9CDB8),
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.4,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text.rich(
                    TextSpan(
                      text: '$label  ',
                      style: const TextStyle(color: AppColors.mintSoft, fontSize: 14, fontWeight: FontWeight.w500),
                      children: [
                        TextSpan(
                          text: S.of(value, total),
                          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 13,
                child: total <= _maxStars
                    ? CustomPaint(painter: _BeadsPainter(value, total))
                    : Center(child: _Bar(value: value / total)),
              ),
            ],
          ),
        ),
      );
}

/// Xiddigo yaryar sida tusbax: kuwa la dhammeeyay iyo kan socda way buuxaan.
class _BeadsPainter extends CustomPainter {
  const _BeadsPainter(this.value, this.total);

  final int value;
  final int total;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height / 2;
    final gap = total == 1 ? 0.0 : math.min(20.0, (size.width - 2 * r) / (total - 1));
    for (var i = 0; i < total; i++) {
      final path = starPath(Offset(r + i * gap, r), math.min(r, math.max(3.5, gap == 0 ? r : gap * .46)));
      if (i < value) {
        canvas.drawPath(path, Paint()..color = AppColors.mint);
      } else {
        canvas.drawPath(
          path,
          Paint()
            ..color = const Color(0x80A9CDB8)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BeadsPainter old) => old.value != value || old.total != total;
}

class _Bar extends StatelessWidget {
  const _Bar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: LinearProgressIndicator(
          value: value,
          minHeight: 5,
          color: AppColors.mint,
          backgroundColor: const Color(0x33A9CDB8),
        ),
      );
}

/// Xariiqda aayadda, badhamada iyo horumarka casharka.
class _Timeline extends ConsumerStatefulWidget {
  const _Timeline({required this.lesson});

  final Lesson lesson;

  @override
  ConsumerState<_Timeline> createState() => _TimelineState();
}

class _TimelineState extends ConsumerState<_Timeline> {
  late LessonTiming _timing;
  double? _drag;

  @override
  void initState() {
    super.initState();
    _measure();
  }

  @override
  void didUpdateWidget(_Timeline old) {
    super.didUpdateWidget(old);
    if (old.lesson != widget.lesson) _measure();
  }

  void _measure() => _timing = LessonTiming(widget.lesson, ref.read(ayahCatalogProvider));

  @override
  Widget build(BuildContext context) {
    final player = ref.watch(playerProvider);
    final controller = ref.read(playerProvider.notifier);
    if (player.lesson != widget.lesson) return const SizedBox.shrink();
    final length = _timing.ayah(player.sequence.ayahAt(player.index));
    return StreamBuilder<Duration>(
      stream: controller.positions,
      builder: (context, _) {
        final max = length.inMilliseconds.toDouble();
        final at = (_drag ?? controller.position.inMilliseconds.toDouble()).clamp(0.0, max);
        final position = Duration(milliseconds: at.round());
        final elapsed = _timing.elapsed(player.index, position);
        final percent = (elapsed.inMilliseconds / _timing.total.inMilliseconds * 100).floor().clamp(0, 100);
        const small = TextStyle(
          color: AppColors.mintSoft,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          fontFeatures: [FontFeature.tabularFigures()],
        );
        final loading = player.waiting && player.playing;
        return MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.4,
          child: Column(
            children: [
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 5,
                  activeTrackColor: AppColors.mint,
                  inactiveTrackColor: const Color(0x40A9CDB8),
                  thumbColor: Colors.white,
                  overlayColor: const Color(0x33A9CDB8),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: Semantics(
                  label: S.seekLabel,
                  child: Slider(
                    max: max,
                    value: at,
                    semanticFormatterCallback: (v) => S.clock(Duration(milliseconds: v.round())),
                    onChanged: (v) => setState(() => _drag = v),
                    onChangeEnd: (v) async {
                      await controller.seek(Duration(milliseconds: v.round()));
                      if (mounted) setState(() => _drag = null);
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: loading
                    ? Text(
                        S.loadingAudio,
                        style: small,
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [Text(S.clock(position), style: small), Text(S.clock(length), style: small)],
                      ),
              ),
              const SizedBox(height: 6),
              _Buttons(player: player, controller: controller),
              const SizedBox(height: 16),
              _Bar(value: elapsed.inMilliseconds / _timing.total.inMilliseconds),
              const SizedBox(height: 9),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 12,
                  runSpacing: 2,
                  children: [
                    Text('${S.lesson} $percent%', style: small.copyWith(color: Colors.white)),
                    Text(S.remaining(_timing.total - elapsed), style: small),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Buttons extends StatelessWidget {
  const _Buttons({required this.player, required this.controller});

  final PlayerState player;
  final PlayerController controller;

  @override
  Widget build(BuildContext context) {
    Widget side(IconData icon, String tip, VoidCallback? onTap) => IconButton(
          tooltip: tip,
          onPressed: onTap,
          color: Colors.white,
          disabledColor: const Color(0x66A9CDB8),
          iconSize: 38,
          padding: const EdgeInsets.all(12),
          icon: Icon(icon),
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 26,
      children: [
        side(Icons.skip_previous_rounded, S.previousAyah, controller.previous),
        StarPlayButton(playing: player.playing, waiting: player.waiting && player.playing, onTap: controller.toggle),
        side(
          Icons.skip_next_rounded,
          S.nextAyah,
          player.sequence.nextAyah(player.index) == null ? null : controller.next,
        ),
      ],
    );
  }
}

/// Badhanka weyn: xiddigta An-Nuur, oo marba 45° u wareegta.
class StarPlayButton extends StatelessWidget {
  const StarPlayButton({
    super.key,
    required this.playing,
    required this.waiting,
    required this.onTap,
    this.size = 96,
    this.color = AppColors.mint,
    this.iconColor = AppColors.deep,
  });

  final bool playing;
  final bool waiting;
  final VoidCallback onTap;
  final double size;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: playing ? S.pause : S.play,
        excludeSemantics: true,
        onTap: onTap,
        child: Tooltip(
          message: playing ? S.pause : S.play,
          excludeFromSemantics: true,
          child: Pressable(
            scale: .92,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                onTap();
              },
              child: SizedBox.square(
                dimension: size,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedRotation(
                      turns: playing ? .125 : 0,
                      duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.slow,
                      curve: AppMotion.enter,
                      child: StarBadge(size: size, color: color, child: const SizedBox.shrink()),
                    ),
                    if (waiting)
                      SizedBox.square(
                        dimension: size * .36,
                        child: CircularProgressIndicator(strokeWidth: size * .035, color: iconColor),
                      )
                    else
                      Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded, size: size * .48, color: iconColor),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _ProblemCard extends ConsumerWidget {
  const _ProblemCard({required this.problem});

  final AudioProblem problem;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
        liveRegion: true,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: AppColors.errorTint,
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                spacing: 10,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.error,
                    size: 22,
                  ),
                  Expanded(
                    child: Text(
                      S.problemTitle(problem.kind, problem.ayah),
                      style: const TextStyle(color: AppColors.error, fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                S.problemHint(
                  problem.kind,
                  canSkip: ref.watch(playerProvider.select((s) => s.hasLesson && s.sequence.nextAyah(s.index) != null)),
                ),
                style: const TextStyle(color: AppColors.deep, fontSize: 14.5, height: 1.4),
              ),
              const SizedBox(height: 12),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: ref.read(playerProvider.notifier).play,
                child: const Text(S.retry),
              ),
            ],
          ),
        ),
      );
}

/// "Casharka waad dhammaysay" (§8), dib-u-ciyaar ama cashar cusub.
class _Finished extends ConsumerWidget {
  const _Finished({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 10),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: math.max(0, box.maxHeight - 34)),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: AppMotion.reduced(context) ? 1 : 0, end: 1),
                    duration: const Duration(milliseconds: 1500),
                    builder: (_, t, _) => CustomPaint(size: const Size.square(220), painter: _BurstPainter(t)),
                  ),
                  const SizedBox(height: 26),
                  Semantics(
                    header: true,
                    liveRegion: true,
                    child: Text(
                      S.finishedTitle,
                      textAlign: TextAlign.center,
                      style: text.headlineSmall?.copyWith(color: Colors.white, fontSize: 27),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(S.finishedBlessing, style: TextStyle(color: AppColors.mint, fontSize: 17, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 18),
                  Text(
                    '${lesson.surah.name} · ${S.range(lesson.start, lesson.end)}\n'
                    '${S.times(lesson.ayahRepeat)} · ${S.rounds(lesson.lessonRepeat)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.mintSoft, fontSize: 15.5, height: 1.6),
                  ),
                  const SizedBox(height: 34),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.mint, foregroundColor: AppColors.deep),
                    onPressed: ref.read(playerProvider.notifier).replay,
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text(S.replay),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: AppColors.mint, width: 1.4),
                    ),
                    onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                    child: const Text(S.newLesson),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Nuurku wuu fidayaa: xiddigta dhexe, sideed xiddigood iyo calaamadda sax.
class _BurstPainter extends CustomPainter {
  const _BurstPainter(this.t);

  final double t;

  static double _part(double t, double from, double to, Curve c) =>
      c.transform(((t - from) / (to - from)).clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    final unit = size.width / 220;
    final main = _part(t, 0, .5, AppMotion.pop);
    final rays = _part(t, .28, .85, AppMotion.enter);
    final check = _part(t, .4, .75, Curves.easeOutCubic);
    // Xariiqyo xiddig ah oo fidaya.
    for (var i = 1; i <= 2; i++) {
      canvas.drawPath(
        starPath(Offset.zero, (62 + 20.0 * i * rays) * unit * main),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = AppColors.mint.withValues(alpha: (.5 - .18 * i) * rays),
      );
    }
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + math.pi / 8;
      final d = (54 + 48 * rays) * unit;
      canvas.drawPath(
        starPath(Offset(math.cos(a), math.sin(a)) * d, (i.isEven ? 7 : 4.5) * unit * rays),
        Paint()..color = AppColors.mint.withValues(alpha: rays),
      );
    }
    canvas
      ..save()
      ..rotate((1 - main) * -math.pi / 2);
    canvas.drawPath(starPath(Offset.zero, 58 * unit * main), Paint()..color = AppColors.mint);
    canvas.restore();
    if (check > 0) {
      final path = Path()
        ..moveTo(-20 * unit, 1 * unit)
        ..lineTo(-6 * unit, 15 * unit)
        ..lineTo(21 * unit, -14 * unit);
      final metric = path.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * check),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7.5 * unit
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = AppColors.deep,
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}
