import '../audio/ayah_catalog.dart';
import '../models/lesson.dart';
import 'play_sequence.dart';

/// Dhererka casharka iyo inta laga dhegaystay, oo ku saleysan dhererka dhabta
/// ah ee fayl kasta.
class LessonTiming {
  LessonTiming(this.lesson, AyahCatalog catalog)
      : _ayahs = [
          for (final a in catalog.range(lesson.surahNumber, lesson.start, lesson.end)) a.duration,
        ];

  final Lesson lesson;
  final List<Duration> _ayahs;

  late final Duration _round = _ayahs.fold(Duration.zero, (s, d) => s + d) * lesson.ayahRepeat;
  late final Duration total = _round * lesson.lessonRepeat;

  Duration ayah(int ayah) => _ayahs[ayah - lesson.start];

  Duration elapsed(int index, Duration position) {
    final p = PlaySequence(lesson).at(index);
    final length = ayah(p.ayah);
    return _round * (p.round - 1) +
        _ayahs.take(p.ayah - lesson.start).fold(Duration.zero, (s, d) => s + d) * lesson.ayahRepeat +
        length * (p.ayahRepeat - 1) +
        (position < length ? position : length);
  }
}
