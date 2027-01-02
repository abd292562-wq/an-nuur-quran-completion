import 'dart:io';

import 'package:an_nuur_quran/audio/ayah_catalog.dart';
import 'package:an_nuur_quran/data/quran_text.dart';
import 'package:an_nuur_quran/data/reciters.dart';
import 'package:an_nuur_quran/data/surahs.dart';
import 'package:an_nuur_quran/models/ayah_audio.dart';
import 'package:an_nuur_quran/models/lesson.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AyahRange', () {
    test('T4: suurad kasta, 1 ilaa aayadda ugu dambaysa waa la aqbalaa', () {
      for (final s in surahs) {
        final r = AyahRange(s.ayahs).pick(1)!.pick(s.ayahs)!;
        expect((r.start, r.end, r.count), (1, s.ayahs, s.ayahs));
      }
    });

    test('FR-04: ka baxsan suuradda waa la diidaa', () {
      expect(const AyahRange(7).pick(0), isNull);
      expect(const AyahRange(7).pick(8), isNull);
      expect(const AyahRange(7).pick(2)!.pick(8), isNull);
    });

    test('T5: dhammaad ka yar bilowga waa la diidaa; la mid ah waa la aqbalaa', () {
      final r = const AyahRange(7).pick(5)!;
      expect(r.pick(4), isNull);
      expect(r.pick(5)!.count, 1);
      expect(r.pick(6)!.count, 2);
    });

    test('bilow cusub: dhammaadka waa la hayaa haddii uu weli sax yahay', () {
      final r = const AyahRange(20).pick(5)!.pick(10)!;
      final kept = r.focus(RangeEdge.start).pick(8)!;
      expect((kept.start, kept.end), (8, 10));
      final dropped = r.focus(RangeEdge.start).pick(12)!;
      expect((dropped.start, dropped.end, dropped.active), (12, null, RangeEdge.end));
    });

    test('suuradda oo dhan', () => expect(const AyahRange(286).whole.count, 286));
  });

  group('Lesson', () {
    test('Tusaalaha §8: Al-Faatixa 2–4, 3 jeer, 2 wareeg = 18 dhageysi', () {
      final l = Lesson(surahNumber: 1, start: 2, end: 4, ayahRepeat: 3, lessonRepeat: 2);
      expect(l.ayahCount, 3);
      expect(l.totalPlays, 18);
    });

    test('FR-07, FR-08: 1 iyo 100 waa la aqbalaa; 0 iyo 101 waa la diidaa', () {
      Lesson make(int a, int l) => Lesson(surahNumber: 1, start: 1, end: 7, ayahRepeat: a, lessonRepeat: l);
      expect(make(1, 1).totalPlays, 7);
      expect(make(100, 100).totalPlays, 70000);
      for (final bad in [0, 101]) {
        expect(() => make(bad, 1), throwsRangeError);
        expect(() => make(1, bad), throwsRangeError);
      }
      expect(clampRepeat(0), 1);
      expect(clampRepeat(500), 100);
    });

    test('aayado khaldan waa la diidaa', () {
      expect(() => Lesson(surahNumber: 1, start: 4, end: 3), throwsRangeError);
      expect(() => Lesson(surahNumber: 1, start: 1, end: 8), throwsRangeError);
      expect(() => Lesson(surahNumber: 115, start: 1, end: 1), throwsRangeError);
    });
  });

  test('previewAyahs', () {
    expect(previewAyahs(5, 5), [5]);
    expect(previewAyahs(2, 5), [2, 3, 4, 5]);
    expect(previewAyahs(1, 286), [1, 2, null, 286]);
  });

  group('Qaariyiinta iyo metadata-ga', () {
    test('T6: Sheekh Al-Xusari oo keliya', () => expect(Reciter.arabicName, 'الشيخ محمود خليل الحصري'));

    test('T14: aayad kasta waxay leedahay fayl app-ka ku jira iyo dherer dhab ah', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final catalog = await AyahCatalog.load();
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      for (final (platform, name) in [(TargetPlatform.android, '002255.ogg'), (TargetPlatform.iOS, '002255.m4a')]) {
        debugDefaultTargetPlatformOverride = platform;
        expect(catalog.audio(2, 255).asset, 'assets/audio/ayahs/$name');
      }
      // Galku wuxuu hayaa codka hal nooc: kii `tool/build_audio.py` loo weydiiyay.
      final iphone = File('assets/audio/ayahs/001001.m4a').existsSync();
      debugDefaultTargetPlatformOverride = iphone ? TargetPlatform.iOS : TargetPlatform.android;
      final shipped = (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().toSet();
      final all = <AyahAudio>[for (final s in surahs) ...catalog.range(s.number, 1, s.ayahs)];
      expect(all.length, 6236);
      expect([for (final a in all) if (!shipped.contains(a.asset)) a.fileName], isEmpty);
      expect(shipped.where((a) => a.startsWith('assets/audio/ayahs/')).length, 6236, reason: 'wax dheeraad ah');
      for (final a in all) {
        final kbps = File(a.asset).lengthSync() * 8 / a.duration.inMilliseconds;
        if (a.duration.inMilliseconds < 800 || kbps < 4 || kbps > 80) fail('${a.fileName}: ${a.duration}, $kbps kbps');
      }
    });

    test('Qoraalka Qur\'aanku waa dhan yahay, booskiisuna waa sax', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final q = await QuranText.load();
      // Xarfaha oo keliya: kala horreynta calaamadaha Unicode way kala duwanaan kartaa.
      String letters(int s, int a) => q.ayah(s, a).replaceAll(RegExp('[^\u0621-\u064A\u0671 ]'), '');
      expect(letters(1, 1), 'بسم ٱلله ٱلرحمن ٱلرحيم');
      expect(letters(2, 1), 'الم');
      expect(letters(112, 1), 'قل هو ٱلله أحد');
      expect(letters(114, 6), 'من ٱلجنة وٱلناس');
      expect(QuranText.arabicDigits(255), '٢٥٥');
    });
  });
}
