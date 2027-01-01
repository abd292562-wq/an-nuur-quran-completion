import 'package:audio_service/audio_service.dart';
import 'package:material_ui/material_ui.dart' show Color;

/// Waxa shaashadda qufulan iyo ogeysiiska ka muuqda.
class NowPlaying {
  const NowPlaying({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    this.duration,
    this.position = Duration.zero,
    this.playing = false,
    this.waiting = false,
  });

  final String id;
  final String title;
  final String artist;
  final String album;
  final Duration? duration;
  final Duration position;
  final bool playing;
  final bool waiting;
}

/// Amarrada ka yimaada ogeysiiska, samaacadda ama shaashadda qufulan.
abstract interface class MediaCommands {
  Future<void> play();
  Future<void> pause();
  Future<void> next();
  Future<void> previous();
  Future<void> seek(Duration position);
}

abstract interface class MediaControls {
  void attach(MediaCommands commands);

  /// `null` = casharku wuu dhammaaday; ogeysiiska ka saar.
  void publish(NowPlaying? now);
}

/// Haddii nidaamku ogeysiiska diido, app-ku weli wuu shaqeeyaa.
class NoMediaControls implements MediaControls {
  const NoMediaControls();

  @override
  void attach(MediaCommands commands) {}

  @override
  void publish(NowPlaying? now) {}
}

/// Dhageysiga gadaasha (background) iyo badhamada nidaamka, `audio_service`.
class SystemMediaControls extends BaseAudioHandler with SeekHandler implements MediaControls {
  SystemMediaControls();

  static Future<MediaControls> create() async {
    try {
      return await AudioService.init(
        builder: SystemMediaControls.new,
        config: const AudioServiceConfig(
          androidNotificationChannelId: 'com.annuuronline.an_nuur_quran.dhageysi',
          androidNotificationChannelName: 'Dhageysiga casharka',
          androidNotificationIcon: 'drawable/ic_stat_annuur',
          notificationColor: Color(0xFF3E8E7E),
          // Wicitaan kadib app-ka gadaasha ku jira waa in uu iskii u sii wado;
          // Android 12+ taas wuu diidaa haddii adeegga foreground-ka laga baxo.
          androidStopForegroundOnPause: false,
        ),
      ).timeout(const Duration(seconds: 8));
    } on Object {
      return const NoMediaControls();
    }
  }

  MediaCommands? _commands;

  @override
  void attach(MediaCommands commands) => _commands = commands;

  @override
  void publish(NowPlaying? now) {
    if (now == null) {
      playbackState.add(PlaybackState());
      return;
    }
    final item = MediaItem(
      id: now.id,
      title: now.title,
      artist: now.artist,
      album: now.album,
      duration: now.duration,
    );
    if (mediaItem.value != item || mediaItem.value?.title != item.title) mediaItem.add(item);
    playbackState.add(PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        now.playing ? MediaControl.pause : MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: const {MediaAction.seek},
      androidCompactActionIndices: const [0, 1, 2],
      processingState: now.waiting ? AudioProcessingState.buffering : AudioProcessingState.ready,
      playing: now.playing,
      updatePosition: now.position,
    ));
  }

  @override
  Future<void> play() async => _commands?.play();

  @override
  Future<void> pause() async => _commands?.pause();

  @override
  Future<void> skipToNext() async => _commands?.next();

  @override
  Future<void> skipToPrevious() async => _commands?.previous();

  @override
  Future<void> seek(Duration position) async => _commands?.seek(position);

  @override
  Future<void> stop() async {
    await _commands?.pause();
    publish(null);
    await super.stop();
  }

  /// App-ka oo "recents" laga saaray: haddii aan waxba la ciyaarayn, adeegga jooji.
  @override
  Future<void> onTaskRemoved() async {
    if (!playbackState.value.playing) await stop();
  }
}
