/// Hal suurad (dukumentiga §11).
class Surah {
  const Surah(this.number, this.name, this.arabic, this.ayahs);

  /// Lambarka iyo kala horreynta mushafka (1–114).
  final int number;

  /// Magaca oo Af-Soomaali loo qoray.
  final String name;
  final String arabic;
  final int ayahs;
}
