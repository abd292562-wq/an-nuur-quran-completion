import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

import 'audio_engine.dart';

/// [AudioEngine] dhab ah: ExoPlayer (Android) iyo AVQueuePlayer (iOS).
///
/// just_audio ayaa maamusha audio focus: wicitaan ama app kale marka uu codka
/// qaato wuu hakanayaa, kadibna wuu sii wadanayaa; samaacadda oo la saarona
/// waa hakad.
class JustAudioEngine implements AudioEngine {
  JustAudioEngine() {
    // "Speech": app kale marka uu cod gaaban sii daayo Qur'aanka waa la
    // hakinayaa halkii codka laga yarayn lahaa.
    AudioSession.instance.then((s) => s.configure(const AudioSessionConfiguration.speech())).ignore();
  }

  final _player = AudioPlayer();

  @override
  EngineState get state => _state(_player.playerEvent);

  @override
  late final Stream<EngineState> states = _player.playerEventStream.map(_state).distinct();

  static EngineState _state(PlayerEvent e) => EngineState(
        index: e.playbackEvent.currentIndex,
        playing: e.playing,
        phase: switch (e.playbackEvent.processingState) {
          ProcessingState.idle => EnginePhase.idle,
          ProcessingState.loading => EnginePhase.loading,
          ProcessingState.buffering => EnginePhase.buffering,
          ProcessingState.ready => EnginePhase.ready,
          ProcessingState.completed => EnginePhase.completed,
        },
      );

  @override
  Stream<Object> get errors => _player.errorStream;

  @override
  Duration get position => _player.position;

  @override
  late final Stream<Duration> positions = _player.createPositionStream(
    minPeriod: const Duration(milliseconds: 100),
    maxPeriod: const Duration(milliseconds: 250),
  );

  @override
  Future<void> load(List<String> paths, {Duration position = Duration.zero}) async {
    await _player.setAudioSources(
      [for (final p in paths) AudioSource.file(p)],
      initialIndex: 0,
      initialPosition: position,
    );
  }

  @override
  Future<void> append(List<String> paths) =>
      _player.addAudioSources([for (final p in paths) AudioSource.file(p)]);

  @override
  Future<void> play() async {
    // `AudioPlayer.play` waxay dhammaataa marka la hakiyo: ha sugin.
    _player.play().ignore();
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() => _player.stop();
}
