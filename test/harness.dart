import 'package:an_nuur_quran/app.dart';
import 'package:an_nuur_quran/audio/ayah_catalog.dart';
import 'package:an_nuur_quran/data/quran_text.dart';
import 'package:an_nuur_quran/player/player_controller.dart';
import 'package:an_nuur_quran/state/lesson_controller.dart';
import 'package:an_nuur_quran/state/lesson_store.dart';
import 'package:an_nuur_quran/state/session_store.dart';
import 'package:an_nuur_quran/widgets/ayah_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart' hide EnginePhase;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

late AyahCatalog catalog;
late QuranText quran;
late FakeEngine engine;
late MemoryFiles files;
late FakeMedia media;

/// Farta iyo xogta dhabta ah ee app-ka.
Future<void> loadApp() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  catalog = await AyahCatalog.load();
  quran = await QuranText.load();
  await loadFonts();
}

/// Qalab cusub: mashiin iyo faylal madhan.
void resetDevice([Map<String, Object> prefs = const {}]) {
  SharedPreferences.setMockInitialValues(prefs);
  files = MemoryFiles();
}

Future<void> loadFonts() async {
  for (final (family, files) in [
    ('Figtree', ['Figtree-Regular', 'Figtree-Medium', 'Figtree-SemiBold', 'Figtree-Bold', 'Figtree-ExtraBold']),
    ('Amiri', ['Amiri-Regular', 'Amiri-Bold']),
    ('UthmanicHafs', ['UthmanicHafs']),
  ]) {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(rootBundle.load('assets/fonts/$f.ttf'));
    }
    await loader.load();
  }
}

Future<void> launch(WidgetTester tester, {Size size = const Size(390, 844), double text = 1}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final prefs = await SharedPreferences.getInstance();
  engine = FakeEngine();
  media = FakeMedia();
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(), // app cusub oo la furay
    overrides: [
      lessonStoreProvider.overrideWithValue(LessonStore(prefs)),
      sessionStoreProvider.overrideWithValue(SessionStore(prefs)),
      ayahCatalogProvider.overrideWithValue(catalog),
      audioFilesProvider.overrideWithValue(files),
      audioEngineProvider.overrideWithValue(engine),
      mediaControlsProvider.overrideWithValue(media),
      quranTextProvider.overrideWith((ref) => quran),
    ],
    child: const QuranCompletionApp(),
  ));
  await tester.pumpAndSettle();
}

