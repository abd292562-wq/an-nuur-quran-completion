import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_motion.dart';
import '../core/theme/app_theme.dart';
import '../data/surahs.dart';
import '../models/lesson.dart';
import '../models/surah.dart';
import '../player/player_controller.dart';
import '../state/lesson_controller.dart';
import '../widgets/animated_mark.dart';
import '../widgets/mini_player.dart';
import '../widgets/motion.dart';
import '../widgets/star_badge.dart';
import '../widgets/star_panel.dart';
import 'ayah_screen.dart';
import 'repeat_screen.dart';

/// Shaashadda koowaad (§6.1): astaanta, casharkii u dambeeyay iyo 114-ka
/// suuradood.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  List<Surah> _results = surahs;

  // Meesha dhageysigu marayo ha kaydsanaato intaanu nidaamku app-ka xidhin.
  late final _lifecycle = AppLifecycleListener(onHide: () => ref.read(playerProvider.notifier).save());

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onSearch(String q) => setState(() => _results = searchSurahs(q));

  void _clear() {
    _search.clear();
    _onSearch('');
  }

  void _open(Widget screen) {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final chosen = ref.watch(lessonProvider);
    // Casharka player-ka ku jira hoosta ayuu ka muuqdaa; laba jeer ha tusin.
    final playing = ref.watch(playerProvider.select((p) => p.finished ? null : p.lesson));
    final last = chosen == playing ? null : chosen;
    final searching = _search.text.trim().isNotEmpty;
    final side = math.max(16.0, (MediaQuery.sizeOf(context).width - AppTheme.maxWidth) / 2);
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    final searchBar = 56 + 24 * math.min<double>(scale, _SearchField.maxScale);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        bottomNavigationBar: const MiniPlayer(),
        body: Scrollbar(
          controller: _scroll,
          interactive: true,
          child: CustomScrollView(
            controller: _scroll,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverAppBar(
                pinned: true,
                automaticallyImplyLeading: false,
                toolbarHeight: 0,
                expandedHeight: 78 + 84 * scale + searchBar,
                backgroundColor: AppColors.deep,
                systemOverlayStyle: SystemUiOverlayStyle.light,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppTheme.panelRadius)),
                ),
                clipBehavior: Clip.antiAlias,
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.pin,
                  background: _Header(side: side + 4, bottom: searchBar),
                ),
                bottom: PreferredSize(
                  preferredSize: Size.fromHeight(searchBar),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(side, 4, side, 16),
                    child: _SearchField(controller: _search, onChanged: _onSearch, onClear: _clear),
                  ),
                ),
              ),
              if (last != null && !searching)
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(side, 20, side, 0),
                  sliver: SliverToBoxAdapter(
                    child: Reveal(
                      child: _LastLessonCard(
                        lesson: last,
                        onTap: () => _open(const RepeatScreen()),
                      ),
                    ),
                  ),
                ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(side + 4, 22, side + 4, 10),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(S.allSurahs, style: Theme.of(context).textTheme.titleMedium),
                        ),
                      ),
                      Text(
                        S.number(_results.length),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
              if (_results.isEmpty)
                SliverFillRemaining(hasScrollBody: false, child: _NoResults(query: _search.text.trim()))
              else ...[
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(side, 0, side, 12),
                  sliver: DecoratedSliver(
                    decoration: BoxDecoration(
                      color: AppColors.paper,
                      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                      boxShadow: AppTheme.softShadow,
                    ),
                    sliver: SliverList.separated(
                      itemCount: _results.length,
                      separatorBuilder: (_, _) => const Divider(indent: 76, endIndent: 18),
                      itemBuilder: (_, i) => _SurahRow(
                        key: ValueKey(_results[i].number),
                        surah: _results[i],
                        onTap: () => _open(AyahScreen(surah: _results[i])),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.only(bottom: 16 + MediaQuery.paddingOf(context).bottom),
                  sliver: SliverToBoxAdapter(
                    child: Center(
                      child: TextButton(
                        onPressed: () => showLicensePage(context: context, applicationName: S.appName),
                        child: const Text(S.sources),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.side, required this.bottom});

  final double side;
  final double bottom;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: AppMotion.reduced(context) ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 1100),
        curve: Curves.easeOutCubic,
        builder: (_, t, child) => CustomPaint(painter: GirihPainter(t), child: child),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(side, 14, side, bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 50,
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.2,
                    child: Row(
                      children: [
                        const AnimatedMark(size: 46, onDark: true),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                S.brand,
                                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, height: 1.1),
                              ),
                              Text(
                                S.product,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: AppColors.mintSoft, fontSize: 13.5, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                        ExcludeSemantics(
                          child: Text(
                            'القرآن',
                            textDirection: TextDirection.rtl,
                            style: AppTheme.arabic(size: 27, color: AppColors.mint, height: 1.2),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                Semantics(
                  header: true,
                  child: Text(
                    S.homeTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontSize: 25),
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ),
      );
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged, required this.onClear});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  static const double maxScale = 1.3;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: maxScale,
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          textInputAction: TextInputAction.search,
          autocorrect: false,
          style: const TextStyle(fontSize: 16, color: AppColors.deep),
          decoration: InputDecoration(
            hintText: S.searchHint,
            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.jadeInk),
            suffixIcon: controller.text.isEmpty
                ? null
                : IconButton(
                    tooltip: S.clearSearch,
                    onPressed: onClear,
                    icon: const Icon(Icons.close_rounded, color: AppColors.muted),
                  ),
          ),
        ),
      );
}

class _LastLessonCard extends StatelessWidget {
  const _LastLessonCard({required this.lesson, required this.onTap});

  final Lesson lesson;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Pressable(
      child: Material(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(S.lastLesson, style: text.bodySmall?.copyWith(color: AppColors.deep, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(
                        '${lesson.surah.name} · ${S.range(lesson.start, lesson.end)}',
                        style: text.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${S.times(lesson.ayahRepeat)} · ${S.rounds(lesson.lessonRepeat)}',
                        style: text.bodySmall?.copyWith(color: AppColors.deep),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(color: AppColors.deep, shape: BoxShape.circle),
                  child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, semanticLabel: S.continueLesson),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SurahRow extends StatelessWidget {
  const _SurahRow({super.key, required this.surah, required this.onTap});

  final Surah surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '${surah.number}. ${surah.name}, ${S.ayahs(surah.ayahs)}',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 11, 18, 11),
            child: Row(
              children: [
                StarBadge(
                  child: Text(
                    '${surah.number}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.deep),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(surah.name, style: text.titleMedium),
                      const SizedBox(height: 1),
                      Text(S.ayahs(surah.ayahs), style: text.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(surah.arabic, textDirection: TextDirection.rtl, style: AppTheme.arabic(size: 23)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(32, 40, 32, 32),
        child: Column(
          children: [
            const StarBadge(size: 72, child: Icon(Icons.search_off_rounded, size: 30, color: AppColors.jadeInk)),
            const SizedBox(height: 18),
            Text(S.noResults(query), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              S.noResultsHint,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      );
}
