import 'package:an_nuur_quran/audio/problem.dart';
import 'package:an_nuur_quran/core/l10n/strings.dart';
import 'package:an_nuur_quran/core/licenses.dart';
import 'package:flutter_test/flutter_test.dart' hide EnginePhase;
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

Future<void> tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Finder button(String label) => find.widgetWithText(FilledButton, label);
bool enabled(WidgetTester t, String label) => t.widget<FilledButton>(button(label)).onPressed != null;
Finder cell(int n) => find.bySemanticsLabel(RegExp('^${S.ayahLabel(n)}(,|\$)'));

void main() {
  setUpAll(loadApp);
  setUp(resetDevice);

  testWidgets('T1: app cusub xulashada ayuu toos u furaa, login ma jiro', (tester) async {
    await launch(tester);
    expect(find.text('Al-Faatiha'), findsOneWidget);
    expect(find.text(S.lastLesson), findsNothing);
    for (final word in ['login', 'signup', 'email', 'password', 'akoon']) {
      expect(find.textContaining(RegExp(word, caseSensitive: false)), findsNothing);
    }
  });

  testWidgets('Socodka oo dhan + T12: casharku wuu kaydsan yahay', (tester) async {
    final semantics = tester.ensureSemantics();
    await launch(tester);
    await tap(tester, find.text('Al-Faatiha'));

    // T3: dhammaan 7-da aayadood.
    for (var i = 1; i <= 7; i++) {
      expect(cell(i), findsOneWidget);
    }
    expect(enabled(tester, S.next), isFalse);
    await tap(tester, cell(3));
    // T5: dhammaad ka yar bilowga.
    await tap(tester, cell(1));
    expect(find.text(S.endBeforeStart(3)), findsOneWidget);
    expect(enabled(tester, S.next), isFalse);
    await tap(tester, cell(4));
    expect(find.text(S.endBeforeStart(3)), findsNothing);
    expect(find.text('Aayadaha 3–4'), findsOneWidget);
    // Bilowga beddel.
    await tap(tester, find.text(S.start));
    await tap(tester, cell(2));
    expect(find.text('Aayadaha 2–4'), findsOneWidget);
    await tap(tester, button(S.next));

    // T6: hal qaari; si toos ah ayaa ku celcelinta loo gudbayaa.
    expect(find.text('الشيخ محمود خليل الحصري'), findsOneWidget);
    expect(find.textContaining('الشيخ'), findsOneWidget);
    expect(find.text(S.change), findsOneWidget);

    // 3 jeer (default), 2 wareeg = 18.
    await tap(tester, find.bySemanticsLabel('${S.more}: ${S.lessonRepeat}'));
    expect(find.text(S.total(18)), findsOneWidget);
    expect(find.textContaining('Ku dhawaad'), findsOneWidget);

    // Xir oo mar kale fur.
    await launch(tester);
    expect(find.text('Al-Faatiha · Aayadaha 2–4'), findsOneWidget);
    await tap(tester, find.text(S.lastLesson));
    expect(find.text(S.total(18)), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('T7, T8: ku celcelintu 1–100 kama baxdo', (tester) async {
    final semantics = tester.ensureSemantics();
    resetDevice({
      'last_surah': 1, 'start_ayah': 1, 'end_ayah': 7,
      'ayah_repeat': 99, 'lesson_repeat': 2,
    });
    await launch(tester);
    await tap(tester, find.text(S.lastLesson));
    final more = find.bySemanticsLabel('${S.more}: ${S.ayahRepeat}');
    final less = find.bySemanticsLabel('${S.less}: ${S.lessonRepeat}');
    for (var i = 0; i < 3; i++) {
      await tap(tester, more);
      await tap(tester, less);
    }
    expect(find.bySemanticsLabel('${S.ayahRepeat}: 100 jeer'), findsOneWidget);
    expect(find.bySemanticsLabel('${S.lessonRepeat}: 1 jeer'), findsOneWidget);

    // Gacan ku qorid: 101 waa la diidaa, 100 waa la aqbalaa.
    await tap(tester, find.bySemanticsLabel('${S.lessonRepeat}: 1 jeer'));
    await tester.enterText(find.byType(TextField), '101');
    await tap(tester, button(S.ok));
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.enterText(find.byType(TextField), '100');
    await tap(tester, button(S.ok));
    expect(find.text(S.total(70000)), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('Haynta badhanka: tiradu si degdeg ah ayay u kordhaysaa, 100-na way ku joogsataa', (tester) async {
    final semantics = tester.ensureSemantics();
    resetDevice({'last_surah': 1, 'start_ayah': 1, 'end_ayah': 7});
    await launch(tester);
    await tap(tester, find.text(S.lastLesson));
    final g = await tester.startGesture(tester.getCenter(find.bySemanticsLabel('${S.more}: ${S.ayahRepeat}')));
    await tester.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < 160; i++) {
      await tester.pump(const Duration(milliseconds: 70));
    }
    await g.up();
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('${S.ayahRepeat}: 100 jeer'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('T4: Al-Baqara oo dhan, iyo lambar gacanta lagu qoro', (tester) async {
    final semantics = tester.ensureSemantics();
    await launch(tester);
    await tap(tester, find.text('Al-Baqara'));
    await tap(tester, find.text(S.wholeSurah));
    expect(find.text('286 aayadood'), findsOneWidget);
    await tap(tester, find.text(S.end)); // hore ayuu firfircoon u yahay: qoraal
    await tester.enterText(find.byType(TextField), '255');
    await tap(tester, button(S.ok));
    expect(find.text('Aayadaha 1–255'), findsOneWidget);
    expect(cell(255), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('Raadinta: natiijo, madhnaan, tirtirid', (tester) async {
    await launch(tester);
    await tester.enterText(find.byType(TextField), 'mulk');
    await tester.pumpAndSettle();
    expect(find.text('Al-Mulk'), findsOneWidget);
    expect(find.text('Al-Faatiha'), findsNothing);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text(S.noResults('zzz')), findsOneWidget);
    await tap(tester, find.byTooltip(S.clearSearch));
    expect(find.text('Al-Faatiha'), findsOneWidget);
  });

  // T13: qoraalku ma buuxdhaafo (overflow = tijaabadu way dhacdaa).
  for (final (name, size, text) in [
    ('taleefan yar', const Size(320, 568), 1.0),
    ('Android caadi ah', const Size(360, 760), 1.0),
    ('qoraal weyn 1.6x', const Size(360, 760), 1.6),
    ('qoraal weyn 2x', const Size(412, 915), 2.0),
    ('tablet', const Size(1024, 768), 1.0),
  ]) {
    testWidgets('T13: $name', (tester) async {
      final semantics = tester.ensureSemantics();
      resetDevice({
        'last_surah': 63, 'start_ayah': 1, 'end_ayah': 11,
        'ayah_repeat': 100, 'lesson_repeat': 100,
      });
      await launch(tester, size: size, text: text);
      await tap(tester, find.text(S.lastLesson));
      await tester.scrollUntilVisible(find.text(S.total(110000)), 200, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tap(tester, find.text(S.change));
      expect(cell(1), findsOneWidget);
      await tap(tester, button(S.next));
      expect(find.text(S.repeatTitle), findsOneWidget);
      semantics.dispose();
    });
  }

  const lesson = {
    'last_surah': 1, 'start_ayah': 2, 'end_ayah': 3,
    'ayah_repeat': 2, 'lesson_repeat': 2,
  };

  Future<void> startLesson(WidgetTester tester) async {
    await tap(tester, find.text(S.lastLesson));
    await tap(tester, button(S.startListening));
  }

  testWidgets('Player-ka ka bax oo isla markiiba mini player-ka xir: shaashadda baxaysa ma jabto', (tester) async {
    final semantics = tester.ensureSemantics();
    resetDevice(lesson);
    await launch(tester);
    await startLesson(tester);
    await tap(tester, find.bySemanticsLabel(S.pause));
    await tap(tester, find.byTooltip(S.closePlayer));
    await tap(tester, find.byTooltip(S.back));
    await tap(tester, find.textContaining('Al-Faatiha · Aayadda')); // mini player-ka
    await tester.tap(find.byTooltip(S.closePlayer));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(find.byTooltip(S.closeLesson));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    }
    await tester.pumpAndSettle();
    expect(find.textContaining('Al-Faatiha · Aayadda'), findsNothing);
    semantics.dispose();
  });

  testWidgets('Dhageysi: bilow, tiro, hakad, mini player, dhammaad, cashar cusub', (tester) async {
    final semantics = tester.ensureSemantics();
    resetDevice(lesson);
    await launch(tester);
    await startLesson(tester);
    expect(find.text('${quran.ayah(1, 2)} \u06DD٢'), findsOneWidget);
    expect(find.bySemanticsLabel('${S.ayahCounter} 1 ee 2'), findsOneWidget);
    engine.finishFile();
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('${S.ayahCounter} 2 ee 2'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel(S.pause));
    expect(engine.state.playing, isFalse);

    // Ka bax: casharku wuu hadhayaa, halkiisiina waa lagu noqonayaa.
    await tap(tester, find.byTooltip(S.closePlayer));
    expect(button(S.continueListening), findsOneWidget);
    await tap(tester, find.byTooltip(S.back));
    expect(find.text('Al-Faatiha · Aayadda 2'), findsOneWidget);
    expect(find.text('Jeerka 2 ee 2 · Wareegga 1 ee 2'), findsOneWidget);
    expect(find.text(S.lastLesson), findsNothing);
    await tap(tester, find.bySemanticsLabel(S.play));
    for (var i = 1; i < 8; i++) {
      engine.finishFile();
      await tester.pumpAndSettle();
      if (i == 3) {
        await tap(tester, find.textContaining('Al-Faatiha · Aayadda'));
        expect(find.bySemanticsLabel('${S.roundCounter} 2 ee 2'), findsOneWidget);
      }
    }
    expect(find.text(S.finishedTitle), findsOneWidget);
    await tap(tester, button(S.replay));
    expect(find.bySemanticsLabel('${S.roundCounter} 1 ee 2'), findsOneWidget);
    for (var i = 0; i < 8; i++) {
      engine.finishFile();
      await tester.pumpAndSettle();
    }
    await tap(tester, find.text(S.newLesson));
    expect(find.text(S.homeTitle), findsOneWidget);
    expect(find.text(S.lastLesson), findsOneWidget);
    semantics.dispose();
  });

  testWidgets("Ilaha: qoraalka Qur'aanka iyo farta laysinkooda ayaa app-ka ku jira", (tester) async {
    registerLicenses();
    await launch(tester);
    await tester.enterText(find.byType(TextField), 'Faatiha');
    await tester.pumpAndSettle();
    await tap(tester, find.text(S.sources));
    expect(find.text("Qoraalka Qur'aanka"), findsOneWidget);
    await tap(tester, find.text("Qoraalka Qur'aanka"));
    expect(find.textContaining('CC BY 4.0'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, find.text("Codka Qur'aanka"));
    expect(find.textContaining('surahquran.com/mp3/Al-Hussary'), findsOneWidget);
  });

  testWidgets('Khaladka codka: fariin iyo "isku day mar kale"', (tester) async {
    resetDevice(lesson);
    files.problem = const AudioProblem(ProblemKind.unplayable);
    await launch(tester);
    await startLesson(tester);
    expect(find.text(S.problemTitle(ProblemKind.unplayable, null)), findsOneWidget);
    files.problem = null;
    await tap(tester, button(S.retry));
    expect(find.text(S.problemTitle(ProblemKind.unplayable, null)), findsNothing);
    expect(engine.state.playing, isTrue);
  });

  testWidgets('Ka bilow bilowga: hore ayaa la isu weydiinayaa', (tester) async {
    resetDevice(lesson);
    await launch(tester);
    await startLesson(tester);
    await tap(tester, find.byTooltip(S.nextAyah));
    expect(find.text('${quran.ayah(1, 3)} \u06DD٣'), findsOneWidget);
    await tap(tester, find.byTooltip(S.restart));
    await tap(tester, find.text(S.cancel));
    expect(find.text('${quran.ayah(1, 3)} \u06DD٣'), findsOneWidget);
    await tap(tester, find.byTooltip(S.restart));
    await tap(tester, button(S.restart));
    expect(find.text('${quran.ayah(1, 2)} \u06DD٢'), findsOneWidget);
  });

  // T13: shaashadaha Qaybta 2aad cabbir kasta.
  for (final (name, size, text) in [
    ('taleefan yar', const Size(320, 568), 1.0),
    ('Android caadi ah', const Size(360, 760), 1.0),
    ('qoraal weyn 1.6x', const Size(360, 760), 1.6),
    ('qoraal weyn 2x', const Size(412, 915), 2.0),
    ('taleefan jiifa', const Size(780, 360), 1.0),
    ('tablet', const Size(1024, 768), 1.0),
  ]) {
    testWidgets('T13: player, khalad, dhammaad: $name', (tester) async {
      // Al-Baqara 282–283: aayadda ugu dheer Qur'aanka.
      resetDevice({...lesson, 'last_surah': 2, 'start_ayah': 282, 'end_ayah': 283, 'ayah_repeat': 100, 'lesson_repeat': 1});
      await launch(tester, size: size, text: text);
      await startLesson(tester);
      files.problem = const AudioProblem(ProblemKind.missing);
      files.ready.clear();
      await tap(tester, find.byTooltip(S.nextAyah));
      expect(find.text(S.problemTitle(ProblemKind.missing, 283)), findsOneWidget);
      files.problem = null;
      await tap(tester, button(S.retry));
      for (var i = 0; i < 100; i++) {
        engine.finishFile();
        await tester.pump();
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.text(S.finishedTitle), findsOneWidget);
      await tap(tester, button(S.replay));
      await tap(tester, find.byTooltip(S.closePlayer));
      await tap(tester, find.byTooltip(S.back));
      expect(find.text('Al-Baqara · Aayadda 282'), findsOneWidget);
    });
  }

  testWidgets('Taabashada iyo magacyada badhamada (Android/iOS guidelines)', (tester) async {
    final semantics = tester.ensureSemantics();
    resetDevice({'last_surah': 1, 'start_ayah': 2, 'end_ayah': 4});
    await launch(tester);
    Future<void> check() async {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }

    await check();
    await tap(tester, find.text('Al-Faatiha'));
    await check();
    await tap(tester, button(S.next));
    await check();
    // Player-ka, khaladka, mini player-ka iyo dhammaadka.
    await tap(tester, button(S.startListening));
    await check();
    files.problem = const AudioProblem(ProblemKind.unplayable);
    files.ready.clear();
    await tap(tester, find.byTooltip(S.nextAyah));
    await check();
    files.problem = null;
    await tap(tester, button(S.retry));
    await tap(tester, find.byTooltip(S.closePlayer));
    await tap(tester, find.byTooltip(S.back));
    await tap(tester, find.byTooltip(S.back));
    // Liiska kor u celi: saf rogiddu bar dabooshay badhan yar ma aha.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(find.text(S.homeTitle), findsOneWidget);
    expect(find.text('Al-Faatiha · Aayadda 3'), findsOneWidget);
    await check();
    semantics.dispose();
  });
}
