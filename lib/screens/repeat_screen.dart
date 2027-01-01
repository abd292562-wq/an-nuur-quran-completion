import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../data/reciters.dart';
import '../models/lesson.dart';
import '../player/player_controller.dart';
import '../state/lesson_controller.dart';
import '../widgets/motion.dart';
import '../widgets/repeat_card.dart';
import '../widgets/star_panel.dart';
import '../widgets/step_scaffold.dart';
import 'ayah_screen.dart';
import 'player_screen.dart';

/// Labada ku celcelin ee madax-bannaan (§6.4), soo koobidda casharka iyo
/// "Bilow Dhageysiga".
class RepeatScreen extends ConsumerWidget {
  const RepeatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lesson = ref.watch(lessonProvider)!;
    final controller = ref.read(lessonProvider.notifier);
    return StepScaffold(
      step: 2,
      title: S.repeatTitle,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          Reveal(
            child: RepeatCard(
              key: const ValueKey('ayah-repeat'),
              title: S.ayahRepeat,
              hint: S.ayahRepeatHint,
              value: lesson.ayahRepeat,
              onChanged: controller.setAyahRepeat,
            ),
          ),
          const SizedBox(height: 14),
          Reveal(
            index: 1,
            child: RepeatCard(
              key: const ValueKey('lesson-repeat'),
              title: S.lessonRepeat,
              hint: S.lessonRepeatHint,
              value: lesson.lessonRepeat,
              onChanged: controller.setLessonRepeat,
            ),
          ),
          const SizedBox(height: 14),
          Reveal(index: 2, child: _Summary(lesson: lesson)),
        ],
      ),
      bottom: _Actions(lesson: lesson),
    );
  }
}

class _Actions extends ConsumerWidget {
  const _Actions({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Isla casharkan hore ma loo bilaabay? Markaas halkiisii ka sii wad.
    final ongoing = ref.watch(playerProvider.select((p) => !p.finished && p.lesson == lesson));
    return FilledButton.icon(
      onPressed: () {
        final player = ref.read(playerProvider.notifier);
        ongoing ? player.play() : player.start(lesson);
        Navigator.of(context).push(PlayerScreen.route());
      },
      icon: const Icon(Icons.play_arrow_rounded, size: 26),
      label: Text(ongoing ? S.continueListening : S.startListening),
    );
  }
}

class _Summary extends ConsumerWidget {
  const _Summary({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(ayahCatalogProvider);
    return StarPanel(
      star: false,
      padding: const EdgeInsets.fromLTRB(20, 18, 10, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SummaryRow(
            title: '${lesson.surah.name} · ${S.range(lesson.start, lesson.end)}',
            subtitle: S.ayahs(lesson.ayahCount),
            onChange: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => AyahScreen(surah: lesson.surah, editing: true)),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            Reciter.arabicName,
            textDirection: TextDirection.rtl,
            style: AppTheme.arabic(size: 20, color: Colors.white),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(0, 10, 10, 14),
            child: Divider(color: Color(0x40A9CDB8)),
          ),
          const Text(
            S.howItPlays,
            style: TextStyle(color: AppColors.mintSoft, fontSize: 13.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          _Sequence(lesson: lesson),
          const SizedBox(height: 14),
          Text(
            S.total(lesson.totalPlays),
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -.3),
          ),
          const SizedBox(height: 3),
          Text(
            S.estimate(S.length(catalog.lengthOf(lesson))),
            style: const TextStyle(color: AppColors.mintSoft, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.title, required this.subtitle, required this.onChange});

  final String title;
  final String subtitle;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.3,
                  ),
                ),
                Text(subtitle, style: const TextStyle(color: AppColors.mintSoft, fontSize: 14)),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.mint),
            onPressed: onChange,
            child: Semantics(label: '${S.change}: $title', excludeSemantics: true, child: const Text(S.change)),
          ),
        ],
      );
}

/// Tusaale muuqda oo xeerka §8 ah: aayad kasta x tirada, kadibna wareegyada.
class _Sequence extends StatelessWidget {
  const _Sequence({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 10),
        child: Wrap(
          spacing: 6,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Falaadhu waxay la socotaa waxa ku xiga, si aanay sadar ugu haadin.
            for (final (i, a) in previewAyahs(lesson.start, lesson.end).indexed)
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  if (i > 0) const Icon(Icons.arrow_forward_rounded, size: 15, color: AppColors.mint),
                  if (a == null)
                    const Text('…', style: TextStyle(color: AppColors.mintSoft, fontSize: 18, height: 1))
                  else
                    _Pill('$a', '×${lesson.ayahRepeat}', label: '${S.ayahLabel(a)}, ${S.times(lesson.ayahRepeat)}'),
                ],
              ),
            _Pill(null, S.rounds(lesson.lessonRepeat), filled: true),
          ],
        ),
      );
}

class _Pill extends StatelessWidget {
  const _Pill(this.lead, this.text, {this.label, this.filled = false});

  final String? lead;
  final String text;
  final String? label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? AppColors.deep : Colors.white;
    return Semantics(
      label: label,
      excludeSemantics: label != null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: filled ? AppColors.mint : const Color(0x29A9CDB8),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: [
            if (filled) Icon(Icons.repeat_rounded, size: 16, color: fg),
            if (lead case final l?) Text(l, style: TextStyle(color: fg, fontSize: 15, fontWeight: FontWeight.w800)),
            Text(
              text,
              style: TextStyle(
                color: filled ? fg : AppColors.mint,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
