import 'dart:convert';
import 'dart:io';

import 'package:an_nuur_quran/data/surahs.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hamsada iyo xarakaadka ka saar: ilaha qaar "ابراهيم" ayay qoraan.
String bare(String s) => s
    .replaceAll(RegExp('[\u064B-\u065F\u0670\u0640]'), '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('سبإ', 'سبأ')
    .trim();

void main() {
  final ref = (jsonDecode(File('test/fixtures/surah_reference.json').readAsStringSync())['surahs'] as List)
      .cast<Map<String, dynamic>>();

  test('T2: 114 suuradood, kala horreyn sax ah, 6236 aayadood', () {
    expect(surahs, hasLength(surahCount));
    expect([for (final s in surahs) s.number], [for (var i = 1; i <= 114; i++) i]);
    expect(surahs.fold<int>(0, (n, s) => n + s.ayahs), totalAyahs);
    expect({for (final s in surahs) s.name}, hasLength(114));
    expect({for (final s in surahs) s.arabic}, hasLength(114));
  });

  test('T2: tirada aayadaha waxay la mid tahay laba ilo oo madax-bannaan', () {
    for (final (i, r) in ref.indexed) {
      final s = surahs[i];
      expect(s.number, r['n']);
      expect(s.ayahs, r['quranJson'], reason: s.name);
      expect(s.ayahs, r['quranMeta'], reason: s.name);
    }
  });

  test('Magacyada Carabigu waxay la mid yihiin isha', () {
    for (final (i, r) in ref.indexed) {
      expect(bare(surahs[i].arabic), bare(r['name'] as String), reason: '${i + 1}');
    }
  });

  group('Raadinta', () {
    List<int> find(String q) => [for (final s in searchSurahs(q)) s.number];

    test('madhan = dhammaan', () => expect(find('  '), hasLength(114)));
    test('lambar', () {
      expect(find('114'), [114]);
      expect(find('11'), [11, 110, 111, 112, 113, 114]);
      expect(find('٣٦'), [36]);
    });
    test('magac Soomaali, qoraallo kala duwan', () {
      expect(find('faatiha'), [1]);
      expect(find('Fatiha'), [1]);
      expect(find('raxmaan'), [55]);
      expect(find('rahman'), [55]);
      expect(find('yasin'), [36]);
      expect(find('al baqara'), [2]);
      expect(find("saba'"), [34]);
    });
    test('magac Carabi', () {
      expect(find('الفاتحة'), [1]);
      expect(find('الاخلاص'), [112]);
      expect(find('ال عمران'), [3]);
    });
    test('aan jirin', () => expect(find('zzz'), isEmpty));
  });
}
