import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../player/player_controller.dart';
import '../screens/player_screen.dart';

/// Casharka socda ama la hakiyay, hoosta Home-ka: hal taabasho ayaa lagu
/// noqonayaa player-ka.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerProvider);
    final lesson = player.lesson;
    if (lesson == null || player.finished) return const SizedBox.shrink();
    final controller = ref.read(playerProvider.notifier);
    final p = player.point;
    final title = '${lesson.surah.name} · ${S.ayahLabel(p.ayah)}';
    final detail = player.problem == null
        ? '${S.ayahCounter} ${S.of(p.ayahRepeat, lesson.ayahRepeat)} · ${S.roundCounter} ${S.of(p.round, lesson.lessonRepeat)}'
        : S.problemTitle(player.problem!.kind, player.problem!.ayah);
    return ColoredBox(
      color: AppColors.mist,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 12),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppTheme.maxWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Material(
                color: AppColors.deep,
                elevation: 6,
                shadowColor: const Color(0x66123B36),
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.of(context).push(PlayerScreen.route()),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 9, 6, 9),
                    child: Row(
                      children: [
                        StarPlayButton(
                          size: 54,
                          playing: player.playing,
                          waiting: player.waiting && player.playing,
                          onTap: controller.toggle,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: MediaQuery.withClampedTextScaling(
                            maxScaleFactor: 1.4,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  detail,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: AppColors.mintSoft, fontSize: 13.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (!player.playing)
                          IconButton(
                            tooltip: S.closeLesson,
                            color: AppColors.mintSoft,
                            onPressed: controller.close,
                            icon: const Icon(Icons.close_rounded),
                          )
                        else
                          const Padding(
                            padding: EdgeInsets.all(12),
                            child: Icon(Icons.keyboard_arrow_up_rounded, color: AppColors.mintSoft),
                          ),
                      ],
                    ),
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
