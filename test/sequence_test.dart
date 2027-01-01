import 'package:an_nuur_quran/models/lesson.dart';
import 'package:an_nuur_quran/player/lesson_timing.dart';
import 'package:an_nuur_quran/player/play_sequence.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

Lesson lesson({int surah = 1, int start = 2, int end = 4, int ayah = 3, int round = 2}) => Lesson(
      surahNumber: surah,
      start: start,
      end: end,
      ayahRepeat: ayah,
      lessonRepeat: round,
    );

void main() {
  test('§8: Al-Faatiha 2–4, x3, 2 wareeg', () {
    final s = PlaySequence(lesson());
    expect([for (var i = 0; i < s.total; i++) s.ayahAt(i)], [2, 2, 2, 3, 3, 3, 4, 4, 4, 2, 2, 2, 3, 3, 3, 4, 4, 4]);
    expect(s.at(0), (ayah: 2, ayahRepeat: 1, round: 1));
    expect(s.at(5), (ayah: 3, ayahRepeat: 3, round: 1));
    expect(s.at(17), (ayah: 4, ayahRepeat: 3, round: 2));
    expect(() => s.at(18), throwsRangeError);
  });

  test('T7, T8: xadka 1 iyo 100, dhageysi kasta hal mar ayaa la tirinayaa', () {
    for (final (a, r) in [(1, 1), (100, 1), (1, 100), (100, 100)]) {
      final s = PlaySequence(lesson(ayah: a, round: r));
      final expected = [
        for (var round = 1; round <= r; round++)
          for (var ayah = 2; ayah <= 4; ayah++)
            for (var n = 1; n <= a; n++) (ayah: ayah, ayahRepeat: n, round: round),
      ];
      expect(s.total, expected.length);
      for (var i = 0; i < expected.length; i++) {
        if (s.at(i) != expected[i] || s.indexOf(expected[i]) != i) fail('dhageysiga $i: ${s.at(i)}');
      }
    }
  });

  test('Xigta iyo hore: aayad dhan ayaa laga gudbaa, wareegyadana way isku xiran yihiin', () {
    final s = PlaySequence(lesson());
    expect(s.nextAyah(1), 3); // 2 (jeerka 2aad) -> 3 (jeerka 1aad)
    expect(s.nextAyah(8), 9); // 4 -> wareegga 2aad, aayadda 2
    expect(s.nextAyah(15), isNull);
    expect(s.previousAyah(10), 6); // wareegga 2aad, 2 -> wareegga 1aad, 4
    expect(s.previousAyah(2), 0);
  });

  test('Aayadaha soo socda ee horay loo soo qaadanayo', () {
    final s = PlaySequence(lesson());
    expect(s.upcoming(4, 5), [3, 4, 2]);
    expect(s.upcoming(16, 5), [4]);
    expect(PlaySequence(lesson(surah: 2, start: 1, end: 286, ayah: 100, round: 100)).upcoming(0, 3), [1, 2, 3]);
  });

  test('Dhererka casharka iyo inta laga dhegaystay', () {
    // Aayadda n = 5.0 + n*0.1 ilbiriqsi (fakes.dart).
    final t = LessonTiming(lesson(), fakeCatalog());
    expect(t.total, const Duration(milliseconds: (5200 + 5300 + 5400) * 3 * 2));
    expect(t.elapsed(0, Duration.zero), Duration.zero);
    expect(t.elapsed(4, const Duration(seconds: 1)), const Duration(milliseconds: 5200 * 3 + 5300 + 1000));
    expect(t.elapsed(17, const Duration(hours: 1)), t.total);
  });
}
