import 'dart:async';

import 'package:an_nuur_quran/audio/audio_files.dart';
import 'package:an_nuur_quran/audio/problem.dart';
import 'package:an_nuur_quran/data/reciters.dart';
import 'package:an_nuur_quran/models/lesson.dart';
import 'package:an_nuur_quran/player/audio_engine.dart';
import 'package:an_nuur_quran/player/play_sequence.dart';
import 'package:an_nuur_quran/player/player_controller.dart';
import 'package:an_nuur_quran/state/session_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart' hide EnginePhase;
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

void main() {
  final catalog = fakeCatalog();
  late FakeEngine engine;
  late FakeAssets assets;
  late AudioFiles files;
  late FakeMedia media;
  late ProviderContainer app;

  Future<void> launch() async {
    engine = FakeEngine();
    media = FakeMedia();
    app = ProviderContainer(overrides: [
      audioEngineProvider.overrideWithValue(engine),
      audioFilesProvider.overrideWithValue(files),
      ayahCatalogProvider.overrideWithValue(catalog),
      sessionStoreProvider.overrideWithValue(SessionStore(await SharedPreferences.getInstance())),
      mediaControlsProvider.overrideWithValue(media),
    ]);
    app.listen(playerProvider, (_, _) {});
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    assets = FakeAssets();
    files = tempFiles(assets);
    await launch();
  });
  tearDown(() {
    app.dispose();
    files.cache.parent.deleteSync(recursive: true);
  });

  PlayerController player() => app.read(playerProvider.notifier);
  PlayerState state() => app.read(playerProvider);
  Lesson lesson({int start = 2, int end = 4, int ayah = 3, int round = 2}) => Lesson(
        surahNumber: 1,
        start: start,
        end: end,
        ayahRepeat: ayah,
        lessonRepeat: round,
      );
  bool ready() => state().playing && !state().waiting && engine.state.phase == EnginePhase.ready;

  /// Dhageyso ilaa casharku ka dhammaado, adigoo hubinaya tirada shaashadda.
  Future<void> listenAll(Lesson l) async {
    final s = PlaySequence(l);
    for (var i = 0; i < s.total; i++) {
      await until(() => ready() && state().index == i, reason: 'dhageysiga $i, ${state().index} ${engine.state}');
      if (state().point != s.at(i)) fail('dhageysiga $i: ${state().point}');
      engine.finishFile();
    }
    await until(() => state().finished);
  }

  List<int> heardAyahs() => [for (final f in engine.heard) int.parse(ayahOf(f).substring(3))];

  test('§8: 2,2,2,3,3,3,4,4,4 laba wareeg, kadib "dhammaaday"', () async {
    await player().start(lesson());
    await listenAll(lesson());
    expect(heardAyahs(), [2, 2, 2, 3, 3, 3, 4, 4, 4, 2, 2, 2, 3, 3, 3, 4, 4, 4]);
    expect(state().playing, isFalse);
    expect(media.last, isNull, reason: 'ogeysiiska waa la saaray');
    // Aayad kasta hal mar ayaa app-ka laga soo bixiyay.
    expect([...assets.requests]..sort(), ['001002.m4a', '001003.m4a', '001004.m4a']);
  });

  test('T7: aayad kasta 100 jeer', () async {
    final l = lesson(end: 3, ayah: 100, round: 1);
    await player().start(l);
    await listenAll(l);
    expect(heardAyahs(), [...List.filled(100, 2), ...List.filled(100, 3)]);
  });

  test('T8: casharka 100 wareeg (liiska mashiinku wuu cusboonaysiiyaa isaga)', () async {
    final l = lesson(ayah: 1, round: 100);
    await player().start(l);
    await listenAll(l);
    expect(heardAyahs(), [for (var i = 0; i < 100; i++) ...[2, 3, 4]]);
    expect(engine.loads, greaterThan(1));
  });

  test('Hakad, sii wad iyo buffering tirada ma khaldaan', () async {
    final l = lesson(end: 3, round: 1);
    await player().start(l);
    for (var i = 0; i < 6; i++) {
      await until(() => ready() && state().index == i);
      engine.buffering(true);
      await until(() => state().waiting);
      expect(state().playing, isTrue);
      engine.buffering(false);
      await player().pause();
      expect(state().playing, isFalse);
      expect(state().index, i);
      await player().play();
      await until(ready);
      engine.finishFile();
    }
    await until(() => state().finished);
    expect(heardAyahs(), [2, 2, 2, 3, 3, 3]);
  });

  test('T9: xigta, hore iyo seek', () async {
    await player().start(lesson());
    await until(ready);
    engine.finishFile();
    await until(() => state().index == 1);
    await media.commands!.next(); // ogeysiiska nidaamka
    await until(() => ready() && state().index == 3);
    expect(ayahOf(engine.current!), '001003');
    await player().seek(const Duration(seconds: 2));
    expect(engine.position, const Duration(seconds: 2));
    await player().seek(const Duration(hours: 1));
    expect(engine.position, catalog.audio(1, 3).duration);
    await player().previous();
    await until(() => ready() && state().index == 0);
    expect(ayahOf(engine.current!), '001002');
    await player().pause();
    await player().next();
    await until(() => !state().waiting);
    expect((state().index, state().playing), (3, false), reason: 'hakad ku jir marka la gudbo');
  });

  test('T14: codku waa Al-Xusari iyo aayadda la doortay', () async {
    await player().start(lesson());
    await until(ready);
    expect(engine.current, endsWith('/001002.m4a'));
    expect(media.last!.title, 'Al-Faatiha · Aayadda 2');
    expect(media.last!.artist, Reciter.arabicName);
  });

  test('Wicitaan: nidaamku wuu hakiyaa, kadib wuu sii daayaa', () async {
    await player().start(lesson());
    await until(ready);
    engine.interrupt(playing: false);
    await until(() => !state().playing);
    expect(media.last!.playing, isFalse);
    engine.interrupt(playing: true);
    await until(() => state().playing);
    expect(state().index, 0);
  });

  test('Codka maqan: fariin ayaa la tusaa, lama boodo; ardaygu isagaa gudbi kara', () async {
    assets.missing.add('001003.m4a');
    await player().start(lesson(ayah: 1, round: 1));
    await until(ready);
    engine.finishFile();
    await until(() => state().problem != null);
    expect(state().problem, const AudioProblem(ProblemKind.missing, ayah: 3));
    expect((state().index, state().playing), (1, false));
    await player().next();
    await until(ready);
    expect(ayahOf(engine.current!), '001004');
  });

  test('Codka maqan: "isku day mar kale" way shaqaysaa marka la helo', () async {
    assets.missing.add('001002.m4a');
    await player().start(lesson());
    await until(() => state().problem != null);
    assets.missing.clear();
    await player().play();
    await until(ready);
    expect((ayahOf(engine.current!), state().problem), ('001002', null));
  });

  test('Nidaamku kaydka ku meelgaarka ah wuu tirtiray: casharku wuu sii socdaa', () async {
    final l = lesson();
    await player().start(l);
    await until(ready);
    await player().pause();
    files.cache.deleteSync(recursive: true);
    await player().next();
    await player().play();
    await until(ready);
    expect(ayahOf(engine.current!), '001003');
    expect(files.local(catalog.audio(1, 3)), isNotNull);
  });

  test('T12: app-ka xir oo fur: halkii iyo ilbiriqsigii ayaa laga sii wadaa', () async {
    await player().start(lesson());
    for (var i = 0; i < 10; i++) {
      await until(() => ready() && state().index == i);
      engine.finishFile();
    }
    await until(() => ready() && state().index == 10);
    engine.at(const Duration(milliseconds: 2700));
    player().save();
    app.dispose();
    final requests = assets.requests.length;
    await launch();
    expect((state().lesson, state().index, state().playing), (lesson(), 10, false));
    expect(state().point, (ayah: 2, ayahRepeat: 2, round: 2));
    expect(player().position, const Duration(milliseconds: 2700));
    expect(engine.loads, 0, reason: 'ardaygu wuxuu riixaa marka uu diyaar yahay');
    await player().play();
    await until(ready);
    expect(engine.position, const Duration(milliseconds: 2700));
    expect(assets.requests.length, requests);
  });

  test('Cashar dhammaaday lama soo celiyo; dib-u-dhageysi eber ayuu ka bilaabmaa', () async {
    final l = lesson(end: 2, ayah: 1, round: 1);
    await player().start(l);
    await listenAll(l);
    await player().replay();
    await until(ready);
    expect(state().index, 0);
    engine.finishFile();
    await until(() => state().finished);
    app.dispose();
    await launch();
    expect(state().hasLesson, isFalse);
  });

  test('Mashiinka oo jaba: hal mar ayuu iskii u soo kabtaa, kadib fariin', () async {
    await player().start(lesson());
    await until(ready);
    engine.fail();
    await until(() => engine.loads == 2 && ready());
    engine.fail();
    await until(() => state().problem != null);
    expect(state().problem!.kind, ProblemKind.unplayable);
  });

  test('Fayl aan furmin: fariin, ma aha aamusnaan', () async {
    engine.failLoad = StateError('codec');
    await player().start(lesson());
    await until(() => state().problem != null);
    expect(state().problem, const AudioProblem(ProblemKind.unplayable, ayah: 2));
    expect(files.local(catalog.audio(1, 2)), isNull, reason: 'mar dambe app-ka ha laga soo koobiyeeyo');
  });

  test('Gudub degdeg ah: kii u dambeeyay oo keliya ayaa la ciyaaraa', () async {
    assets.gate = Completer();
    unawaited(player().start(lesson(end: 7)));
    await until(() => state().waiting);
    for (var i = 0; i < 4; i++) {
      unawaited(player().next());
    }
    assets.gate!.complete();
    await until(ready);
    expect(ayahOf(engine.current!), '001006');
    expect(engine.loads, 1);
  });

  test('Hakad intii codka la diyaarinayay: marka uu yimaado ma bilaabmo', () async {
    assets.gate = Completer();
    unawaited(player().start(lesson()));
    await until(() => assets.requests.isNotEmpty);
    await player().pause();
    assets.gate!.complete();
    await until(() => !state().waiting);
    expect((state().playing, engine.state.playing), (false, false));
    await player().play();
    await until(ready);
  });

  test('Xir: ogeysiiska iyo meeshii kaydsanayd way baxaan', () async {
    await player().start(lesson());
    await until(ready);
    await player().close();
    expect(state().hasLesson, isFalse);
    expect(media.last, isNull);
    app.dispose();
    await launch();
    expect(state().hasLesson, isFalse);
  });
}
