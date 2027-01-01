import 'dart:async';

import 'package:an_nuur_quran/app.dart';
import 'package:an_nuur_quran/core/l10n/strings.dart';
import 'package:an_nuur_quran/main.dart' as app;
import 'package:an_nuur_quran/models/lesson.dart';
import 'package:an_nuur_quran/player/player_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// App-ka dhabta ah, codka dhabta ah iyo mashiinka codka ee nidaamka
/// (AVPlayer / ExoPlayer), waqti dhab ah:
///
///     flutter test integration_test/app_test.dart -d QALABKA
///
/// `--dart-define=SAWIR=3`: shaashad kasta 3 s ku hay, si sawir looga qaado.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> waitFor(WidgetTester tester, bool Function() done, String what, {int seconds = 60}) async {
    final clock = Stopwatch()..start();
    while (!done()) {
      if (clock.elapsed.inSeconds > seconds) fail('Waqtigii waa dhaafay: $what');
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> hold(WidgetTester tester) async {
    final clock = Stopwatch()..start();
    while (clock.elapsed.inSeconds < const int.fromEnvironment('SAWIR')) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> see(WidgetTester tester, Finder f) => waitFor(tester, () => f.evaluate().isNotEmpty, '$f');

  Future<void> tap(WidgetTester tester, Finder f) async {
    await see(tester, f);
    await tester.ensureVisible(f);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(f);
    await tester.pump(const Duration(milliseconds: 800));
  }

  testWidgets('Casharka oo dhan: dooro, dhageyso, hakad, dhammee', (tester) async {
    final semantics = tester.ensureSemantics();
    await app.main();
    await see(tester, find.text('Al-Faatiha'));
    await hold(tester);
    await tap(tester, find.text('Al-Faatiha'));
    for (final ayah in [1, 2]) {
      await tap(tester, find.bySemanticsLabel(RegExp('^${S.ayahLabel(ayah)}(,|\$)')));
    }
    await hold(tester);
    await tap(tester, find.widgetWithText(FilledButton, S.next));
    await tap(tester, find.bySemanticsLabel('${S.less}: ${S.ayahRepeat}')); // 3 -> 2
    expect(find.text(S.total(4)), findsOneWidget);
    await hold(tester);
    await tap(tester, find.widgetWithText(FilledButton, S.startListening));

    final container = ProviderScope.containerOf(tester.element(find.byType(QuranCompletionApp)), listen: false);
    PlayerState state() => container.read(playerProvider);
    PlayerController player() => container.read(playerProvider.notifier);
    bool sounding() {
      if (state().problem case final p?) fail('Khalad cod: $p');
      return state().playing && !state().waiting && player().position > const Duration(seconds: 1);
    }

    final heard = <int>[];
    final sub = container.listen(playerProvider, (_, s) {
      if (s.hasLesson && !s.finished && !s.waiting && (heard.isEmpty || heard.last != s.index)) heard.add(s.index);
    });
    await waitFor(tester, sounding, 'codku ma bilaabmin');

    // Hakad: codku wuu joogsadaa. Nidaamku meesha dhabta ah wuxuu soo diraa hakadka
    // kadib, markaa marka hore ha degto, kadibna 3 s yaanay dhaqaaqin.
    await player().pause();
    var at = player().position;
    final still = Stopwatch()..start();
    await waitFor(tester, () {
      if (player().position != at) {
        at = player().position;
        still.reset();
      }
      return still.elapsed > const Duration(seconds: 3);
    }, 'hakad kadib codku wuu socdaa', seconds: 20);
    expect(state().playing, isFalse);

    final clock = Stopwatch()..start();
    await player().play();
    await waitFor(tester, () => state().finished, 'casharku ma dhammaan', seconds: 120);
    expect(find.text(S.finishedTitle), findsOneWidget);
    await hold(tester);
    expect(heard, [0, 1, 2, 3], reason: '1, 1, 2, 2');
    // Codka dhab ahaan ayaa loo dhegaystay, lama boodin (Al-Faatixa 1–2, laba jeer ≈ 23 s).
    // Xad sare ma jiro (120 s mooyee): emulator-ka gaabiya dhismaha fashilin maayo.
    debugPrint('Casharku wuxuu qaatay ${clock.elapsed.inMilliseconds} ms');
    expect(clock.elapsed.inSeconds, greaterThanOrEqualTo(17));
    sub.close();

    // Aayado kala duwan: ta ugu dheer, kuwa goyntooda la saxay, iyo ta ugu dambaysa.
    for (final (surah, ayah) in [(2, 282), (10, 50), (16, 107), (21, 112), (28, 76), (37, 152), (114, 6)]) {
      unawaited(player().start(Lesson(surahNumber: surah, start: ayah, end: ayah)));
      await waitFor(tester, () => state().lesson?.surahNumber == surah && sounding(), '$surah:$ayah');
      await hold(tester);
    }
    await player().close();
    await tester.pump(const Duration(seconds: 1));
    semantics.dispose();
  }, timeout: const Timeout(Duration(minutes: 8)));
}
