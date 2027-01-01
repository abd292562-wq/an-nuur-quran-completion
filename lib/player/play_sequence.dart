import '../models/lesson.dart';

/// Meesha casharku marayo (PlaybackSession, §11). Dhammaan 1 ayay ka bilaabmaan.
typedef PlayPoint = ({int ayah, int ayahRepeat, int round});

/// Xeerka ku celcelinta (§8): aayad kasta N jeer, kadib aayadda xigta; qaybta
/// oo dhan M wareeg.
///
/// Tiro kasta waxaa laga soo saaraa hal lambar: dhageysiga immisaad ee
/// casharka ([index], 0 ilaa [total] - 1). Wax tirsi ah oo gooni ah lama hayo,
/// sidaas darteed hakad, buffering ama dib-u-furid ma khaldi karaan.
class PlaySequence {
  const PlaySequence(this.lesson);

  final Lesson lesson;

  int get total => lesson.totalPlays;
  int get _perRound => lesson.ayahCount * lesson.ayahRepeat;

  PlayPoint at(int index) {
    RangeError.checkValueInInterval(index, 0, total - 1, 'index');
    final inRound = index % _perRound;
    return (
      ayah: lesson.start + inRound ~/ lesson.ayahRepeat,
      ayahRepeat: inRound % lesson.ayahRepeat + 1,
      round: index ~/ _perRound + 1,
    );
  }

  int ayahAt(int index) => lesson.start + index % _perRound ~/ lesson.ayahRepeat;

  int indexOf(PlayPoint p) =>
      (p.round - 1) * _perRound + (p.ayah - lesson.start) * lesson.ayahRepeat + p.ayahRepeat - 1;

  /// Bilowga aayadda xigta (ama wareegga xiga). `null` = waa aayaddii u
  /// dambaysay ee casharka.
  int? nextAyah(int index) {
    final next = _firstPlay(index) + lesson.ayahRepeat;
    return next < total ? next : null;
  }

  /// Bilowga aayadda ka horraysa; aayadda koowaad dib ayay u bilaabmaysaa.
  int previousAyah(int index) {
    final previous = _firstPlay(index) - lesson.ayahRepeat;
    return previous < 0 ? 0 : previous;
  }

  /// Aayadaha soo socda ee kala duwan, siday u dhici doonaan, laga bilaabo
  /// tan hadda.
  List<int> upcoming(int index, int count) {
    final ayahs = <int>{};
    for (int? i = index; i != null && ayahs.length < count; i = nextAyah(i)) {
      if (!ayahs.add(ayahAt(i))) break;
    }
    return ayahs.toList();
  }

  int _firstPlay(int index) => index - index % lesson.ayahRepeat;
}
