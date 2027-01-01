import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import 'surahs.dart';

/// Qoraalka Mushafka (Xafs, rasmiga Cuthmaani) ee Mujamma'a Boqor Fahad.
/// Isha iyo hubinta: `docs/XAQIIJINTA_XOGTA.md`.
class QuranText {
  const QuranText(this._ayahs);

  final List<String> _ayahs;

  static const asset = 'assets/quran/hafs.txt';

  static Future<QuranText> load([AssetBundle? bundle]) async {
    final lines = (await (bundle ?? rootBundle).loadString(asset, cache: false)).trimRight().split('\n');
    if (lines.length != totalAyahs) throw StateError('Qoraalka Qur\'aanku ma dhamma: ${lines.length}');
    return QuranText(lines);
  }

  String ayah(int surah, int ayah) => _ayahs[ayahIndex(surah, ayah)];

  /// 255 -> "٢٥٥".
  static String arabicDigits(int n) =>
      String.fromCharCodes('$n'.codeUnits.map((c) => c - 0x30 + 0x660));
}
