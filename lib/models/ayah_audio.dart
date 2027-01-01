import '../data/surahs.dart';

/// Codka hal aayad (dukumentiga §11); eeg `AyahCatalog`.
class AyahAudio {
  AyahAudio({required this.surah, required this.ayah, required this.duration})
      : assert(surah >= 1 && surah <= surahCount),
        assert(ayah >= 1 && ayah <= surahByNumber(surah).ayahs);

  final int surah;
  final int ayah;
  final Duration duration;

  /// "002255.m4a" = Al-Baqara, aayadda 255.
  String get fileName => '${'$surah'.padLeft(3, '0')}${'$ayah'.padLeft(3, '0')}.m4a';

  String get asset => 'assets/audio/ayahs/$fileName';
}
