import 'dart:typed_data';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../data/surahs.dart';
import '../models/ayah_audio.dart';
import '../models/lesson.dart';

/// Dhererka 6236-da aayadood (§11), oo laga cabbiray faylasha laftooda.
///
/// `assets/audio/durations.bin`: aayad kasta u32 LE, milli-ilbiriqsi. Waxaa
/// sameeya `tool/build_audio.py`.
class AyahCatalog {
  const AyahCatalog(this._data);

  final ByteData _data;

  static Future<AyahCatalog> load([AssetBundle? bundle]) async =>
      AyahCatalog(await (bundle ?? rootBundle).load('assets/audio/durations.bin'));

  AyahAudio audio(int surah, int ayah) => AyahAudio(
        surah: surah,
        ayah: ayah,
        duration: Duration(milliseconds: _data.getUint32(ayahIndex(surah, ayah) * 4, Endian.little)),
      );

  List<AyahAudio> range(int surah, int start, int end) => [for (var a = start; a <= end; a++) audio(surah, a)];

  /// Inta casharka oo dhan (ku celcelintii oo ay ku jirto) qaadanayo.
  Duration lengthOf(Lesson lesson) =>
      range(lesson.surahNumber, lesson.start, lesson.end).fold(Duration.zero, (sum, a) => sum + a.duration) *
      (lesson.ayahRepeat * lesson.lessonRepeat);
}
