import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_motion.dart';
import '../core/theme/app_theme.dart';
import '../models/lesson.dart';
import '../models/surah.dart';
import '../state/lesson_controller.dart';
import '../widgets/number_dialog.dart';
import '../widgets/star_badge.dart';
import '../widgets/step_scaffold.dart';
import 'repeat_screen.dart';

/// Doorashada bilowga iyo dhammaadka (§6.2): dhammaan lambarrada aayadaha.
class AyahScreen extends ConsumerStatefulWidget {
  const AyahScreen({super.key, required this.surah, this.editing = false});

  final Surah surah;

  /// `true`: laga soo furay bogga ku celcelinta; "Sii wad" halkaas ayuu ku noqdaa.
  final bool editing;

  @override
  ConsumerState<AyahScreen> createState() => _AyahScreenState();
}

class _AyahScreenState extends ConsumerState<AyahScreen> {
  static const _cell = 54.0;
  static const _gridPadding = 10.0;

  late AyahRange _range;
  String? _error;
  ScrollController? _scroll;
  int _columns = 6;

  @override
  void initState() {
    super.initState();
    final last = ref.read(lessonProvider);
    _range = last != null && last.surahNumber == widget.surah.number
        ? AyahRange(widget.surah.ayahs, start: last.start, end: last.end, active: RangeEdge.end)
        : AyahRange(widget.surah.ayahs);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = math.min(MediaQuery.sizeOf(context).width, AppTheme.maxWidth) - 32 - _gridPadding * 2;
    _columns = math.max(5, (width / 56).floor());
    // Haddii qayb hore loo doortay, meesheeda ka fur.
    _scroll ??= ScrollController(initialScrollOffset: _offsetOf(_range.start ?? 1));
  }

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  double _offsetOf(int ayah) => math.max(0, ((ayah - 1) ~/ _columns - 1) * _cell);

  void _pick(int n) {
    final next = _range.pick(n);
    if (next == null) {
      HapticFeedback.heavyImpact();
      setState(() => _error = S.endBeforeStart(_range.start!));
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _range = next;
      _error = null;
    });
  }

  void _set(AyahRange range) => setState(() {
        _range = range;
        _error = null;
      });

  /// Taabashada koowaad goobta ayay firfircoonaysaa; ta labaad lambarka ayay
  /// qoraal ku oggolaanaysaa.
  Future<void> _onField(RangeEdge edge) async {
    if (edge == RangeEdge.end && _range.start == null) return;
    if (_range.active != edge) return _set(_range.focus(edge));
    final isStart = edge == RangeEdge.start;
    final n = await showNumberDialog(
      context,
      title: isStart ? S.start : S.end,
      min: isStart ? 1 : _range.start!,
      max: widget.surah.ayahs,
      initial: isStart ? _range.start : _range.end,
    );
    if (n == null || !mounted) return;
    _pick(n);
    final c = _scroll!;
    if (c.hasClients) {
      c.animateTo(
        math.min(_offsetOf(n), c.position.maxScrollExtent),
        duration: AppMotion.slow,
        curve: AppMotion.enter,
      );
    }
  }

  void _next() {
    ref.read(lessonProvider.notifier).chooseRange(
          surahNumber: widget.surah.number,
          start: _range.start!,
          end: _range.end!,
        );
    final nav = Navigator.of(context);
    widget.editing ? nav.pop() : nav.push(MaterialPageRoute<void>(builder: (_) => const RepeatScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final hint = _range.start == null
        ? S.pickStart
        : _range.end == null
            ? S.pickEnd
            : S.rangeReady;

    return StepScaffold(
      step: 1,
      title: widget.surah.name,
      trailing: Text(
        widget.surah.arabic,
        textDirection: TextDirection.rtl,
        style: AppTheme.arabic(size: 24, color: AppColors.jadeInk),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Row(
              children: [
                Expanded(child: _field(RangeEdge.start, S.start, _range.start)),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.arrow_forward_rounded, size: 20, color: AppColors.muted),
                ),
                Expanded(child: _field(RangeEdge.end, S.end, _range.end)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 8, 6),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  if (_error != null)
                    const Padding(
                      padding: EdgeInsetsDirectional.only(end: 8),
                      child: Icon(Icons.error_outline_rounded, size: 20, color: AppColors.error),
                    ),
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        _error ?? hint,
                        style: text.bodyMedium?.copyWith(
                          height: 1.3,
                          color: _error == null ? AppColors.muted : AppColors.error,
                          fontWeight: _error == null ? FontWeight.w500 : FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      _set(_range.whole);
                    },
                    child: const Text(S.wholeSurah),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (_, box) => Align(
                alignment: Alignment.topCenter,
                child: _grid(maxHeight: box.maxHeight),
              ),
            ),
          ),
        ],
      ),
      bottom: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _range.isComplete ? S.ayahs(_range.count) : S.nothingChosen,
                  style: _range.isComplete ? text.titleLarge?.copyWith(fontWeight: FontWeight.w800) : text.titleMedium,
                ),
                Text(
                  _range.isComplete ? S.range(_range.start!, _range.end!) : S.ayahs(widget.surah.ayahs),
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(148, 56)),
            onPressed: _range.isComplete ? _next : null,
            child: const Text(S.next),
          ),
        ],
      ),
    );
  }

  /// Suuradaha gaagaaban kaarku inta loo baahan yahay ayuu la eg yahay; kuwa
  /// dhaadheer shaashadda ayuu buuxiyaa oo wuu rogmadaa.
  Widget _grid({required double maxHeight}) {
    final rows = (widget.surah.ayahs / _columns).ceil();
    final content = rows * _cell + _gridPadding * 2;
    final fits = content + 20 <= maxHeight;
    return Container(
      height: fits ? content : maxHeight,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: fits
            ? BorderRadius.circular(AppTheme.cardRadius)
            : const BorderRadius.vertical(top: Radius.circular(AppTheme.cardRadius)),
      ),
      child: Scrollbar(
        controller: _scroll,
        interactive: true,
        child: GridView.builder(
          controller: _scroll,
          physics: fits ? const NeverScrollableScrollPhysics() : null,
          padding: EdgeInsets.fromLTRB(_gridPadding, _gridPadding, _gridPadding, fits ? _gridPadding : 28),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: _columns, mainAxisExtent: _cell),
          itemCount: widget.surah.ayahs,
          itemBuilder: (_, i) => _AyahCell(
            ayah: i + 1,
            range: _range,
            columns: _columns,
            onTap: () => _pick(i + 1),
          ),
        ),
      ),
    );
  }

  Widget _field(RangeEdge edge, String label, int? value) => _RangeField(
        label: label,
        value: value,
        active: _range.active == edge,
        enabled: edge == RangeEdge.start || _range.start != null,
        onTap: () => _onField(edge),
      );
}

class _RangeField extends StatelessWidget {
  const _RangeField({
    required this.label,
    required this.value,
    required this.active,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final int? value;
  final bool active;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(18);
    return Semantics(
      button: true,
      enabled: enabled,
      selected: active,
      label: '$label: ${value == null ? '–' : S.ayahLabel(value!)}',
      hint: active ? S.typeNumber : null,
      excludeSemantics: true,
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: AppMotion.medium,
        curve: AppMotion.enter,
        decoration: BoxDecoration(
          color: active ? AppColors.paper : AppColors.mintTint,
          borderRadius: radius,
          border: Border.all(color: active ? AppColors.jade : Colors.transparent, width: 2),
          boxShadow: active ? AppTheme.softShadow : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: enabled ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 9, 10, 9),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: text.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                        Text(
                          value?.toString() ?? '–',
                          style: text.headlineMedium?.copyWith(
                            fontSize: 27,
                            color: value == null ? AppColors.muted : AppColors.deep,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (active) const Icon(Icons.dialpad_rounded, size: 20, color: AppColors.jadeInk),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hal lambar: darfaha waa xiddig madow, inta u dhaxaysa waa suun cagaaran.
class _AyahCell extends StatelessWidget {
  const _AyahCell({required this.ayah, required this.range, required this.columns, required this.onTap});

  final int ayah;
  final AyahRange range;
  final int columns;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isStart = ayah == range.start;
    final isEnd = ayah == range.end;
    final edge = isStart || isEnd;
    final inside = range.contains(ayah);
    final column = (ayah - 1) % columns;
    final first = column == 0;
    final last = column == columns - 1;
    // Darafku bartamihiisa ayuu suunku ka bilaabmaa; haddii safku halkaas ku
    // dhammaado wax suun ah looma baahna.
    final band = inside && !(isStart && (isEnd || last)) && !(isEnd && first);

    return Semantics(
      button: true,
      selected: edge || inside,
      label: [
        S.ayahLabel(ayah),
        if (isStart) S.ayahStart,
        if (isEnd) S.ayahEnd,
        if (inside && !edge) S.ayahInside,
      ].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (band)
              Positioned(
                top: 7,
                bottom: 7,
                // Xoogaa isku dul saar, si aan xariiq u dhex muuqan unugyada.
                left: first ? 0 : -.6,
                right: last ? 0 : -.6,
                child: FractionallySizedBox(
                  alignment: isStart ? Alignment.centerRight : Alignment.centerLeft,
                  widthFactor: edge ? .5 : 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.mintTint,
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(first ? 20 : 0),
                        right: Radius.circular(last ? 20 : 0),
                      ),
                    ),
                  ),
                ),
              ),
            if (!edge && !inside)
              const CustomPaint(
                size: Size.square(44),
                painter: StarPainter(color: Colors.transparent, outline: AppColors.line),
              ),
            AnimatedScale(
              scale: edge ? 1 : .5,
              duration: AppMotion.medium,
              curve: AppMotion.pop,
              child: AnimatedOpacity(
                opacity: edge ? 1 : 0,
                duration: AppMotion.quick,
                child: const CustomPaint(size: Size.square(50), painter: StarPainter(color: AppColors.deep)),
              ),
            ),
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.25,
              child: Text(
                '$ayah',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: edge ? FontWeight.w800 : FontWeight.w600,
                  color: edge ? Colors.white : AppColors.deep,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
