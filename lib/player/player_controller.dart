import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/audio_files.dart';
import '../audio/ayah_catalog.dart';
import '../audio/problem.dart';
import '../core/l10n/strings.dart';
import '../data/reciters.dart';
import '../models/ayah_audio.dart';
import '../models/lesson.dart';
import '../state/session_store.dart';
import 'audio_engine.dart';
import 'media_controls.dart';
import 'play_sequence.dart';

// Waxaa lagu beddelaa `main()` (iyo tijaabooyinka).
final ayahCatalogProvider = Provider<AyahCatalog>((ref) => throw UnimplementedError());
final audioFilesProvider = Provider<AudioFiles>((ref) => throw UnimplementedError());
final audioEngineProvider = Provider<AudioEngine>((ref) => throw UnimplementedError());
final sessionStoreProvider = Provider<SessionStore>((ref) => throw UnimplementedError());
final mediaControlsProvider = Provider<MediaControls>((ref) => const NoMediaControls());

final playerProvider = NotifierProvider<PlayerController, PlayerState>(PlayerController.new);

class PlayerState {
  const PlayerState({
    this.lesson,
    this.index = 0,
    this.playing = false,
    this.waiting = false,
    this.problem,
    this.finished = false,
  });

  /// `null` = wax cashar ah lama dhageysanayo.
  final Lesson? lesson;

  /// Dhageysiga immisaad ee casharka ([PlaySequence]).
  final int index;

  /// Ardaygu ma rabaa in codku socdo? Buffering-ku ma beddelo.
  final bool playing;

  /// Codka aayadda ayaa la diyaarinayaa ama la furayaa.
  final bool waiting;

  final AudioProblem? problem;
  final bool finished;

  bool get hasLesson => lesson != null;
  PlaySequence get sequence => PlaySequence(lesson!);
  PlayPoint get point => sequence.at(index);
}

/// Player-ka casharka: aayadaha u kala horreysii (§8), faylasha diyaari, meesha
/// la marayana kaydi.
///
/// Mashiinka codka waxaa la siiyaa liis fayl oo diyaar ah oo kala go' lahayn;
/// faylka K ee liisku waa dhageysiga `_base + K` ee casharka.
class PlayerController extends Notifier<PlayerState> implements MediaCommands {
  late AudioEngine _engine;
  late AudioFiles _files;
  late AyahCatalog _catalog;
  late SessionStore _sessions;
  late MediaControls _media;

  static const _batch = 8;
  static const _minAhead = 4;

  /// Liisku markuu intan gaaro, aayadda xigta liis cusub ayaa loo furaa.
  static const _maxQueue = 240;
  static const _prefetchAyahs = 5;
  static const _saveEvery = Duration(seconds: 5);

  /// Furitaan kasta wuxuu qaataa lambar; kii gaboobay natiijadiisa waa la
  /// iska dhaafaa.
  int _generation = 0;
  int _base = 0;
  int _queued = 0;
  bool _loaded = false;
  bool _wantsPlay = false;
  int? _recovering;
  Duration _startAt = Duration.zero;
  Duration _savedAt = Duration.zero;
  bool _prefetching = false;
  Future<void> _tail = Future.value();

  @override
  PlayerState build() {
    _engine = ref.watch(audioEngineProvider);
    _files = ref.watch(audioFilesProvider);
    _catalog = ref.watch(ayahCatalogProvider);
    _sessions = ref.watch(sessionStoreProvider);
    _media = ref.watch(mediaControlsProvider)..attach(this);
    // Mashiinku amar ma qaato intuu dhacdo dirayo: ka jawaab marka uu dhammeeyo.
    void after(void Function() react) => scheduleMicrotask(() {
          if (ref.mounted) react();
        });
    final subs = [
      _engine.states.listen((_) => after(_onEngine)),
      _engine.errors.listen((_) => after(_onEngineError)),
      _engine.positions.listen(_onPosition),
    ];
    ref.onDispose(() {
      _generation++;
      for (final s in subs) {
        s.cancel();
      }
    });
    final saved = _sessions.read();
    if (saved == null) return const PlayerState();
    _startAt = saved.position;
    return PlayerState(lesson: saved.lesson, index: PlaySequence(saved.lesson).indexOf(saved.point));
  }

  // --------------------------------------------------------------- Muuqaalka

  Duration get position => _loaded ? _engine.position : _startAt;

  Stream<Duration> get positions => _engine.positions.where((_) => _loaded);

  AyahAudio _audioAt(int index) =>
      _catalog.audio(state.lesson!.surahNumber, state.sequence.ayahAt(index));

  AyahAudio get audio => _audioAt(state.index);

  // --------------------------------------------------------------- Amarrada

  Future<void> start(Lesson lesson) async {
    _recovering = null;
    state = PlayerState(lesson: lesson);
    _files.prune().ignore();
    _wantsPlay = true;
    await _open(0);
  }

  Future<void> replay() => start(state.lesson!);

  @override
  Future<void> play() async {
    if (!state.hasLesson) return;
    if (state.finished) return replay();
    _wantsPlay = true;
    if (_loaded) {
      await _engine.play();
    } else if (state.waiting) {
      _set(playing: true);
    } else {
      await _open(state.index, at: _startAt);
    }
  }

  @override
  Future<void> pause() async {
    if (!state.hasLesson || state.finished) return;
    _wantsPlay = false;
    _set(playing: false);
    await _engine.pause();
    save();
  }

  Future<void> toggle() => state.playing ? pause() : play();

  @override
  Future<void> next() async {
    if (!state.hasLesson || state.finished) return;
    if (state.sequence.nextAyah(state.index) case final i?) await _jump(i);
  }

  @override
  Future<void> previous() async {
    if (!state.hasLesson || state.finished) return;
    await _jump(state.sequence.previousAyah(state.index));
  }

  Future<void> _jump(int index) {
    // Aayad khalad ku jirtay marka laga gudbo, dhageysigu ha sii socdo.
    if (state.problem != null) _wantsPlay = true;
    return _open(index);
  }

  @override
  Future<void> seek(Duration position) async {
    if (!state.hasLesson || state.finished) return;
    final max = audio.duration;
    final to = position < Duration.zero ? Duration.zero : (position > max ? max : position);
    if (_loaded) {
      await _engine.seek(to);
    } else {
      _startAt = to;
    }
    _publish(at: to);
    save(at: to);
  }

  /// Casharka ka bax: ogeysiiska iyo kaydka meesha la marayay waa la tirtiraa.
  Future<void> close() async {
    _reset();
    state = const PlayerState();
    await _sessions.clear();
    await _engine.stop();
  }

  void save({Duration? at}) {
    if (!state.hasLesson || state.finished) return;
    _savedAt = at ?? position;
    _sessions.save((lesson: state.lesson!, point: state.point, position: _savedAt)).ignore();
  }

  // --------------------------------------------------------------- Mashiinka

  /// Fur dhageysiga [index]: haddii faylku maqan yahay, sug ilaa uu yimaado.
  Future<void> _open(int index, {Duration at = Duration.zero}) async {
    final gen = ++_generation;
    _loaded = false;
    _startAt = at;
    state = PlayerState(lesson: state.lesson, index: index, playing: _wantsPlay, waiting: true);
    _publish();
    save(at: at);
    final wanted = _audioAt(index);
    try {
      // Aayaddii hore yaanay sii socon intii tan la diyaarinayo.
      if (_files.local(wanted) == null) await _engine.pause();
      if (gen != _generation) return;
      await _files.ensure(wanted);
      await _serial(() async {
        if (gen != _generation) return;
        if (!_wantsPlay) await _engine.pause();
        final files = _ready(index);
        await _engine.load(files, position: _startAt);
        if (gen != _generation) return;
        // Ardaygu badhanka ayuu riixi karay intii faylku furmayay.
        _wantsPlay ? await _engine.play() : await _engine.pause();
        if (gen != _generation) return;
        _base = index;
        _queued = files.length;
        _loaded = true;
      });
      if (gen != _generation) return;
      _onEngine();
      _prefetch();
    } on AudioProblem catch (p) {
      if (gen == _generation) await _fail(p);
    } on Object {
      if (gen == _generation) {
        // Koobigu wuu dhaawacmi karay: mar dambe app-ka ha laga soo koobiyeeyo.
        await _files.delete(wanted);
        await _fail(AudioProblem(ProblemKind.unplayable, ayah: wanted.ayah));
      }
    }
  }

  void _onEngine() {
    if (!_loaded) return;
    final s = _engine.state; // xaaladda ugu dambaysa, ma aha dhacdo gabowday
    final index = s.index == null ? state.index : _base + s.index!;
    if (s.phase == EnginePhase.completed) {
      index + 1 < state.sequence.total ? _open(index + 1).ignore() : _finish().ignore();
      return;
    }
    // Hakad uu nidaamku sameeyay (wicitaan, samaacad la saaray) waa la mid.
    _wantsPlay = s.playing;
    final moved = index != state.index;
    final waiting = s.phase != EnginePhase.ready;
    if (!moved && s.playing == state.playing && waiting == state.waiting) return;
    state = PlayerState(lesson: state.lesson, index: index, playing: s.playing, waiting: waiting);
    if (moved) {
      _recovering = null;
      save(at: Duration.zero);
      _prefetch();
    }
    _publish();
    _topUp();
  }

  void _onPosition(Duration p) {
    if (!_loaded || !state.playing) return;
    if ((p - _savedAt).abs() >= _saveEvery) save(at: p);
  }

  void _onEngineError() {
    if (!_loaded) return;
    // Tusaale: nidaamku kaydka ayuu tirtiray. Hal mar dib u diyaari.
    if (_recovering == state.index) {
      _loaded = false;
      _fail(AudioProblem(ProblemKind.unplayable, ayah: audio.ayah)).ignore();
      return;
    }
    _recovering = state.index;
    _wantsPlay = state.playing || _wantsPlay;
    _open(state.index).ignore();
  }

  Future<void> _fail(AudioProblem p) async {
    _wantsPlay = false;
    state = PlayerState(lesson: state.lesson, index: state.index, problem: p);
    _publish();
    await _engine.pause();
  }

  Future<void> _finish() async {
    _reset();
    state = PlayerState(lesson: state.lesson, index: state.sequence.total - 1, finished: true);
    await _sessions.clear();
    await _engine.stop();
  }

  void _reset() {
    _generation++;
    _loaded = false;
    _wantsPlay = false;
    _startAt = Duration.zero;
    _media.publish(null);
  }

  /// Faylasha isku xiga ee diyaarka ah laga bilaabo dhageysiga [from].
  List<String> _ready(int from) {
    final known = <int, String?>{};
    final out = <String>[];
    for (var i = from; i < state.sequence.total && out.length < _batch; i++) {
      final path = known.putIfAbsent(state.sequence.ayahAt(i), () => _files.local(_audioAt(i))?.path);
      if (path == null) break;
      out.add(path);
    }
    return out;
  }

  /// Liiska mashiinka ha u ahaado mid had iyo jeer ka horreeya codka, si
  /// aayaduhu aanay u kala go'in.
  void _topUp() {
    final gen = _generation;
    _serial(() async {
      if (gen != _generation || !_loaded) return;
      final end = _base + _queued;
      if (end - 1 - state.index >= _minAhead || _queued >= _maxQueue) return;
      final files = _ready(end);
      if (files.isEmpty) return;
      await _engine.append(files);
      if (gen == _generation) _queued += files.length;
    }).ignore();
  }

  /// Aayadaha soo socda horay u sii diyaari, si aan codku u kala go'in.
  Future<void> _prefetch() async {
    if (_prefetching) return;
    _prefetching = true;
    try {
      while (ref.mounted && state.hasLesson && !state.finished) {
        final missing = state.sequence
            .upcoming(state.index, _prefetchAyahs)
            .map((a) => _catalog.audio(state.lesson!.surahNumber, a))
            .where((a) => _files.local(a) == null)
            .firstOrNull;
        if (missing == null) break;
        await _files.ensure(missing);
        if (ref.mounted) _topUp();
      }
    } on Object {
      // Marka aayadda la gaaro ayaa khaladka la tusayaa, haddii uu weli jiro.
    } finally {
      _prefetching = false;
    }
  }

  /// Amarrada mashiinka mid mid u fuli.
  Future<void> _serial(Future<void> Function() op) {
    final run = _tail.then((_) => op());
    _tail = run.then((_) {}, onError: (_) {});
    return run;
  }

  void _set({required bool playing}) {
    state = PlayerState(
      lesson: state.lesson,
      index: state.index,
      playing: playing,
      waiting: state.waiting,
      problem: state.problem,
      finished: state.finished,
    );
    _publish();
  }

  void _publish({Duration? at}) {
    final lesson = state.lesson;
    if (lesson == null || state.finished) return;
    final a = audio;
    _media.publish(NowPlaying(
      id: a.fileName,
      title: '${lesson.surah.name} · ${S.ayahLabel(a.ayah)}',
      artist: Reciter.arabicName,
      album: S.appName,
      duration: a.duration,
      position: at ?? position,
      playing: state.playing,
      waiting: state.waiting,
    ));
  }
}
