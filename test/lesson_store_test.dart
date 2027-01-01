import 'package:an_nuur_quran/models/lesson.dart';
import 'package:an_nuur_quran/state/lesson_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<LessonStore> store([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    return LessonStore(await SharedPreferences.getInstance());
  }

  test('app cusub: cashar ma jiro, 3 jeer iyo 1 wareeg', () async {
    final s = await store();
    expect(s.readLesson(), isNull);
    expect((s.readAyahRepeat(), s.readLessonRepeat()), (3, 1));
  });

  test('T12: waxa la kaydiyay waa la soo celiyaa', () async {
    final s = await store();
    await s.save(Lesson(
        surahNumber: 67, start: 9, end: 16, ayahRepeat: 7, lessonRepeat: 40));
    final again = LessonStore(await SharedPreferences.getInstance()).readLesson()!;
    expect((again.surahNumber, again.start, again.end), (67, 9, 16));
    expect((again.ayahRepeat, again.lessonRepeat), (7, 40));
  });

  test('xog dhaawacan app-ka ma jebiso', () async {
    for (final bad in <Map<String, Object>>[
      {'last_surah': 0, 'start_ayah': 1, 'end_ayah': 1},
      {'last_surah': 1, 'start_ayah': 5, 'end_ayah': 2},
      {'last_surah': 1, 'start_ayah': 1, 'end_ayah': 99},
      {'last_surah': 'x', 'start_ayah': 1, 'end_ayah': 1},
    ]) {
      expect((await store(bad)).readLesson(), isNull, reason: '$bad');
    }
    final l = (await store({
      'last_surah': 1, 'start_ayah': 1, 'end_ayah': 7,
      'last_reciter': 'ayman_sowaid', 'ayah_repeat': 900, 'lesson_repeat': -4,
    }))
        .readLesson()!;
    expect((l.ayahRepeat, l.lessonRepeat), (100, 1));
  });
}
