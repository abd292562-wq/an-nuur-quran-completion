import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_motion.dart';
import '../core/theme/app_theme.dart';
import '../data/quran_text.dart';
import 'star_badge.dart';

/// Waxaa la akhriyaa marka ugu horraysa ee loo baahdo (1.3 MB).
final quranTextProvider = FutureProvider<QuranText>((ref) => QuranText.load());

/// Aayadda hadda la akhrinayo, sida bog mushaf: xaashi leh xariiq gees ah,
/// lambarkuna xiddig ayuu ku dul fadhiyaa.
class AyahPage extends ConsumerWidget {
  const AyahPage({super.key, required this.surah, required this.ayah});

  final int surah;
  final int ayah;

  static const _badge = 56.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.watch(quranTextProvider).value?.ayah(surah, ayah);
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Positioned.fill(
          top: _badge / 2,
          child: Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.circular(AppTheme.panelRadius),
            ),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.mint, width: 1.2),
                borderRadius: BorderRadius.circular(AppTheme.panelRadius - 7),
              ),
              child: AnimatedSwitcher(
                duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.page,
                switchInCurve: AppMotion.enter,
                switchOutCurve: Curves.easeOut,
                child: text == null
                    ? const SizedBox.expand()
                    : _AyahText(key: ValueKey((surah, ayah)), text: '$text \u06DD${QuranText.arabicDigits(ayah)}'),
              ),
            ),
          ),
        ),
        StarBadge(
          size: _badge,
          color: AppColors.mint,
          outline: AppColors.deep,
          child: Text(
            '$ayah',
            semanticsLabel: '',
            style: TextStyle(
              fontSize: ayah > 99 ? 15 : 18,
              fontWeight: FontWeight.w800,
              color: AppColors.deep,
              letterSpacing: -.3,
            ),
          ),
        ),
      ],
    );
  }
}

/// Fartu waxay qaadataa cabbirka ugu weyn ee aayaddu ku qoranto; aayadaha
/// aadka u dheer waa la roga.
class _AyahText extends StatelessWidget {
  const _AyahText({super.key, required this.text});

  final String text;

  static const _pad = EdgeInsets.fromLTRB(18, 34, 18, 18);
  static const _largest = 42.0;
  static const _smallest = 25.0;

  static TextStyle _style(double size) => TextStyle(
        fontFamily: 'UthmanicHafs',
        fontSize: size,
        height: 1.95,
        color: AppColors.deep,
        letterSpacing: 0,
      );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth - _pad.horizontal;
          final room = box.maxHeight - _pad.vertical;
          // Ardaygu qoraal weyn ayuu doortay: cabbirka ugu yar ha la kordho.
          final floor = MediaQuery.textScalerOf(context).scale(_smallest).clamp(_smallest, _largest);
          var size = _largest;
          final painter = TextPainter(textDirection: TextDirection.rtl, textAlign: TextAlign.center);
          while (size > floor) {
            painter
              ..text = TextSpan(text: text, style: _style(size))
              ..layout(maxWidth: width);
            if (painter.height <= room) break;
            size -= 1.5;
          }
          painter.dispose();
          return SingleChildScrollView(
            padding: _pad,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: room > 0 ? room : 0, minWidth: width),
              child: Center(
                child: MediaQuery.withNoTextScaling(
                  child: Text(
                    text,
                    locale: const Locale('ar'),
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: _style(size < floor ? floor : size),
                  ),
                ),
              ),
            ),
          );
        },
      );
}
