import 'dart:math' as math;

import '../data/surahs.dart';
import 'surah.dart';

const int minRepeat = 1;
const int maxRepeat = 100;

int clampRepeat(int v) => v.clamp(minRepeat, maxRepeat);

/// Casharka ardaygu doortay: suurad, aayado iyo labada ku celcelin.
class Lesson {
  Lesson({
    required this.surahNumber,
    required this.start,
    required this.end,
    this.ayahRepeat = 3,
    this.lessonRepeat = 1,
  }) {
    if (surahNumber < 1 || surahNumber > surahCount) throw RangeError.range(surahNumber, 1, surahCount);
    if (start < 1 || start > surah.ayahs) throw RangeError.range(start, 1, surah.ayahs);
    if (end < start || end > surah.ayahs) throw RangeError.range(end, start, surah.ayahs);
    if (ayahRepeat < minRepeat || ayahRepeat > maxRepeat) throw RangeError.range(ayahRepeat, minRepeat, maxRepeat);
    if (lessonRepeat < minRepeat || lessonRepeat > maxRepeat) {
      throw RangeError.range(lessonRepeat, minRepeat, maxRepeat);
    }
  }

  final int surahNumber;
  final int start;
  final int end;
  final int ayahRepeat;
  final int lessonRepeat;

  Surah get surah => surahByNumber(surahNumber);
  int get ayahCount => end - start + 1;

  /// Inta jeer ee aayad la dhageysanayo casharka oo dhan.
  int get totalPlays => ayahCount * ayahRepeat * lessonRepeat;

  Lesson copyWith({int? ayahRepeat, int? lessonRepeat}) => Lesson(
        surahNumber: surahNumber,
        start: start,
        end: end,
        ayahRepeat: ayahRepeat ?? this.ayahRepeat,
        lessonRepeat: lessonRepeat ?? this.lessonRepeat,
      );

  @override
  bool operator ==(Object other) =>
      other is Lesson &&
      other.surahNumber == surahNumber &&
      other.start == start &&
      other.end == end &&
      other.ayahRepeat == ayahRepeat &&
      other.lessonRepeat == lessonRepeat;

  @override
  int get hashCode => Object.hash(surahNumber, start, end, ayahRepeat, lessonRepeat);
}

enum RangeEdge { start, end }

/// Doorashada bilowga iyo dhammaadka (FR-04, FR-05). Aan la beddeli karin.
class AyahRange {
  const AyahRange(this.ayahs, {this.start, this.end, this.active = RangeEdge.start});

  final int ayahs;
  final int? start;
  final int? end;

  /// Goobta taabashada xigta ay buuxinayso.
  final RangeEdge active;

  bool get isComplete => start != null && end != null;
  int get count => isComplete ? end! - start! + 1 : 0;

  bool contains(int n) => isComplete && n >= start! && n <= end!;

  AyahRange focus(RangeEdge edge) => AyahRange(ayahs, start: start, end: end, active: edge);

  AyahRange get whole => AyahRange(ayahs, start: 1, end: ayahs, active: RangeEdge.end);

  /// Aayadda [n] geli goobta firfircoon. `null` = waa la diiday (ka baxsan
  /// suuradda, ama dhammaad ka yar bilowga).
  AyahRange? pick(int n) {
    if (n < 1 || n > ayahs) return null;
    if (active == RangeEdge.start || start == null) {
      // Bilow cusub oo dhaafay dhammaadkii hore: dhammaadka mar kale dooro.
      final keep = end != null && end! >= n;
      return AyahRange(ayahs, start: n, end: keep ? end : null, active: RangeEdge.end);
    }
    if (n < start!) return null;
    return AyahRange(ayahs, start: start, end: n, active: RangeEdge.end);
  }
}

/// Tusaalaha kala horreynta: aayadaha hore, kadib "…", kadib tan u dambaysa.
List<int?> previewAyahs(int start, int end, {int max = 4}) {
  final count = end - start + 1;
  if (count <= max) return [for (var i = start; i <= end; i++) i];
  return [for (var i = 0; i < math.max(1, max - 2); i++) start + i, null, end];
}
