import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'audio/audio_files.dart';
import 'audio/ayah_catalog.dart';
import 'core/licenses.dart';
import 'player/just_audio_engine.dart';
import 'player/media_controls.dart';
import 'player/player_controller.dart';
import 'state/lesson_controller.dart';
import 'state/lesson_store.dart';
import 'state/old_version.dart';
import 'state/session_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerLicenses();
  final (prefs, support, cache, catalog, media) = await (
    SharedPreferences.getInstance(),
    getApplicationSupportDirectory(),
    getApplicationCacheDirectory(),
    AyahCatalog.load(),
    SystemMediaControls.create(),
  ).wait;
  final files = AudioFiles(cache: Directory('${cache.path}/aayado'));
  removeOldVersionData(prefs, support: support, cache: cache).ignore();
  runApp(
    ProviderScope(
      overrides: [
        lessonStoreProvider.overrideWithValue(LessonStore(prefs)),
        sessionStoreProvider.overrideWithValue(SessionStore(prefs)),
        ayahCatalogProvider.overrideWithValue(catalog),
        audioFilesProvider.overrideWithValue(files),
        audioEngineProvider.overrideWith((ref) => JustAudioEngine()),
        mediaControlsProvider.overrideWithValue(media),
      ],
      child: const QuranCompletionApp(),
    ),
  );
}
