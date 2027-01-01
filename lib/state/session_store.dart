import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/surahs.dart';
import '../models/lesson.dart';
import '../player/play_sequence.dart';

typedef PlaybackSession = ({Lesson lesson, PlayPoint point, Duration position});

/// Meesha dhageysigu marayo (PlaybackSession, §11), si app-ka oo dib loo furo
/// halkiisii looga sii wado (§12).
class SessionStore {
  const SessionStore(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'lesson_session';

  PlaybackSession? read() {
    try {
      final j = jsonDecode(_prefs.getString(_key) ?? 'null');
      if (j is! Map<String, dynamic>) return null;
      final surah = j['surah_id'] as int;
      if (surah < 1 || surah > surahCount) return null;
      final lesson = Lesson(
        surahNumber: surah,
        start: j['start_ayah'] as int,
        end: j['end_ayah'] as int,
        ayahRepeat: j['ayah_repeat'] as int,
        lessonRepeat: j['lesson_repeat'] as int,
      );
      final point = (
        ayah: j['current_ayah'] as int,
        ayahRepeat: j['ayah_repeat_index'] as int,
        round: j['lesson_repeat_index'] as int,
      );
      if (point.ayah < lesson.start || point.ayah > lesson.end) return null;
      if (point.ayahRepeat < 1 || point.ayahRepeat > lesson.ayahRepeat) return null;
      if (point.round < 1 || point.round > lesson.lessonRepeat) return null;
      return (lesson: lesson, point: point, position: Duration(milliseconds: j['playback_position'] as int));
    } on Object {
      // Xog dhaawacan: cashar cusub ayaa la bilaabi karaa.
      return null;
    }
  }

  Future<void> save(PlaybackSession s) => _prefs.setString(
        _key,
        jsonEncode({
          'surah_id': s.lesson.surahNumber,
          'start_ayah': s.lesson.start,
          'end_ayah': s.lesson.end,
          'ayah_repeat': s.lesson.ayahRepeat,
          'lesson_repeat': s.lesson.lessonRepeat,
          'current_ayah': s.point.ayah,
          'ayah_repeat_index': s.point.ayahRepeat,
          'lesson_repeat_index': s.point.round,
          'playback_position': s.position.inMilliseconds,
        }),
      );

  Future<void> clear() => _prefs.remove(_key);
}
