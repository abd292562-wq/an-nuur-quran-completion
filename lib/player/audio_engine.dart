enum EnginePhase { idle, loading, buffering, ready, completed }

class EngineState {
  const EngineState({this.index, this.playing = false, this.phase = EnginePhase.idle});

  /// Faylka hadda ee liiskii u dambeeyay ee [AudioEngine.load].
  final int? index;
  final bool playing;
  final EnginePhase phase;

  @override
  bool operator ==(Object other) =>
      other is EngineState && other.index == index && other.playing == playing && other.phase == phase;

  @override
  int get hashCode => Object.hash(index, playing, phase);

  @override
  String toString() => 'EngineState($index, ${playing ? 'playing' : 'paused'}, ${phase.name})';
}

/// Qalabka codka ciyaara: liis fayl ah oo aan kala go' lahayn. Xeerka ku
/// celcelinta waxba kama oga ([PlaySequence]).
abstract interface class AudioEngine {
  EngineState get state;
  Stream<EngineState> get states;

  /// Khalad dhacay iyadoo la ciyaarayo.
  Stream<Object> get errors;

  Duration get position;
  Stream<Duration> get positions;

  /// Liiska beddel oo diyaari faylka koowaad. `playing` isma beddelo.
  Future<void> load(List<String> paths, {Duration position = Duration.zero});
  Future<void> append(List<String> paths);

  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);

  /// Sii daa codka iyo qalabka (audio focus).
  Future<void> stop();
}
