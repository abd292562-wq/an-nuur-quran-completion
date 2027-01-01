import 'package:shared_preferences/shared_preferences.dart';

import '../data/surahs.dart';
import '../models/lesson.dart';

/// Dejimaha ugu dambeeya oo qalabka ku kaydsan (FR-13). Account ma jiro,
/// xogna telefoonka kama baxdo.
class LessonStore {
  const LessonStore(this._prefs);

  final SharedPreferences _prefs;

  static const _surah = 'last_surah';
  static const _start = 'start_ayah';
  static const _end = 'end_ayah';
  static const _ayahRepeat = 'ayah_repeat';
  static const _lessonRepeat = 'lesson_repeat';

  /// Casharkii u dambeeyay. `null` haddii aan weli la kaydin ama xogtu
  /// dhaawacantay (app-ku markaas cusub ayuu u bilaabmaa).
  Lesson? readLesson() {
    final surah = _int(_surah), start = _int(_start), end = _int(_end);
    if (surah == null || start == null || end == null) return null;
    if (surah < 1 || surah > surahCount) return null;
    if (start < 1 || end < start || end > surahByNumber(surah).ayahs) return null;
    return Lesson(
      surahNumber: surah,
      start: start,
      end: end,
      ayahRepeat: readAyahRepeat(),
      lessonRepeat: readLessonRepeat(),
    );
  }

  int readAyahRepeat() => clampRepeat(_int(_ayahRepeat) ?? 3);
  int readLessonRepeat() => clampRepeat(_int(_lessonRepeat) ?? 1);

  Future<void> save(Lesson lesson) async {
    await Future.wait([
      _prefs.setInt(_surah, lesson.surahNumber),
      _prefs.setInt(_start, lesson.start),
      _prefs.setInt(_end, lesson.end),
      _prefs.setInt(_ayahRepeat, lesson.ayahRepeat),
      _prefs.setInt(_lessonRepeat, lesson.lessonRepeat),
    ]);
  }

  int? _int(String key) {
    final v = _prefs.get(key);
    return v is int ? v : null;
  }
}
