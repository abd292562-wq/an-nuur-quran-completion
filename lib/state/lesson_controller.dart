import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/lesson.dart';
import 'lesson_store.dart';

/// Waxaa lagu beddelaa `main()` (iyo tijaabooyinka).
final lessonStoreProvider = Provider<LessonStore>((ref) => throw UnimplementedError());

/// Casharka hadda la dejinayo; `null` ilaa ardaygu suurad iyo aayado doorto.
final lessonProvider = NotifierProvider<LessonController, Lesson?>(LessonController.new);

/// Isbeddel kasta isla markiiba qalabka ayaa lagu kaydiyaa.
class LessonController extends Notifier<Lesson?> {
  LessonStore get _store => ref.read(lessonStoreProvider);

  @override
  Lesson? build() => _store.readLesson();

  void chooseRange({required int surahNumber, required int start, required int end}) {
    _set(Lesson(
      surahNumber: surahNumber,
      start: start,
      end: end,
      ayahRepeat: state?.ayahRepeat ?? _store.readAyahRepeat(),
      lessonRepeat: state?.lessonRepeat ?? _store.readLessonRepeat(),
    ));
  }

  void setAyahRepeat(int v) => _update((l) => l.copyWith(ayahRepeat: clampRepeat(v)));
  void setLessonRepeat(int v) => _update((l) => l.copyWith(lessonRepeat: clampRepeat(v)));

  void _update(Lesson Function(Lesson) change) {
    if (state case final l?) _set(change(l));
  }

  void _set(Lesson lesson) {
    state = lesson;
    _store.save(lesson);
  }
}
