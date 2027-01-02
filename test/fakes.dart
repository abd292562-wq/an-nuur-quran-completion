import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:an_nuur_quran/audio/audio_files.dart';
import 'package:an_nuur_quran/audio/ayah_catalog.dart';
import 'package:an_nuur_quran/audio/problem.dart';
import 'package:an_nuur_quran/data/surahs.dart';
import 'package:an_nuur_quran/models/ayah_audio.dart';
import 'package:an_nuur_quran/player/audio_engine.dart';
import 'package:an_nuur_quran/player/media_controls.dart';
import 'package:flutter/foundation.dart' show FlutterError;

/// Mashiin cod oo beeni ah: tijaabadu iyadaa go'aamisa goorta fayl dhammaado.
class FakeEngine implements AudioEngine {
  // `sync`, sida just_audio: amar la siiyo intii dhacdo la dirayo wuxuu tuuraa
  // "Cannot fire new event".
  final _states = StreamController<EngineState>.broadcast(sync: true);
  final _positions = StreamController<Duration>.broadcast(sync: true);
  final _errors = StreamController<Object>.broadcast(sync: true);

  List<String> files = [];

  /// Fayl kasta oo si buuxda loo dhegaystay, siday u kala horreeyeen.
  final heard = <String>[];
  int loads = 0;
  Object? failLoad;

  @override
  EngineState state = const EngineState();

  @override
  Duration position = Duration.zero;

  String? get current => state.index == null || state.index! >= files.length ? null : files[state.index!];

  void _set({int? index, bool? playing, EnginePhase? phase}) {
    state = EngineState(
      index: index ?? state.index,
      playing: playing ?? state.playing,
      phase: phase ?? state.phase,
    );
    _states.add(state);
  }

  /// Faylka hadda wuu dhammaaday.
  void finishFile() {
    if (!state.playing || state.phase != EnginePhase.ready) throw StateError('Wax ma socdaan: $state');
    heard.add(current!);
    position = Duration.zero;
    if (state.index! + 1 < files.length) {
      _set(index: state.index! + 1);
    } else {
      _set(phase: EnginePhase.completed);
    }
  }

  void buffering(bool on) => _set(phase: on ? EnginePhase.buffering : EnginePhase.ready);

  /// Nidaamka ayaa hakiyay ama sii daayay (wicitaan).
  void interrupt({required bool playing}) => _set(playing: playing);

  void at(Duration p) {
    position = p;
    _positions.add(p);
  }

  void fail() => _errors.add(StateError('codku wuu jabay'));

  @override
  Stream<EngineState> get states => _states.stream;
  @override
  Stream<Duration> get positions => _positions.stream;
  @override
  Stream<Object> get errors => _errors.stream;

  @override
  Future<void> load(List<String> paths, {Duration position = Duration.zero}) async {
    loads++;
    if (failLoad case final e?) throw e;
    files = [...paths];
    this.position = position;
    _set(index: 0, phase: EnginePhase.loading);
    await Future<void>.value();
    _set(phase: EnginePhase.ready);
  }

  @override
  Future<void> append(List<String> paths) async => files.addAll(paths);
  @override
  Future<void> play() async => _set(playing: true);
  @override
  Future<void> pause() async => _set(playing: false);
  @override
  Future<void> seek(Duration position) async => this.position = position;
  @override
  Future<void> stop() async => _set(playing: false, phase: EnginePhase.idle);
}

class FakeMedia implements MediaControls {
  MediaCommands? commands;
  final log = <NowPlaying?>[];

  NowPlaying? get last => log.lastOrNull;

  @override
  void attach(MediaCommands commands) => this.commands = commands;
  @override
  void publish(NowPlaying? now) => log.add(now);
}

/// App beeni ah: fayl kasta magaciisa ayuu ku jiraa, si loo hubiyo aayadda la
/// ciyaaray.
class FakeAssets {
  final requests = <String>[];

  /// Kuwa app-ka ka maqan.
  final missing = <String>{};

  /// Halkan ku sug, ilaa la furo.
  Completer<void>? gate;

  static List<int> audio(String asset) => utf8.encode('$asset|' * 200);

  Future<ByteData> read(String asset) async {
    requests.add(asset.split('/').last);
    if (gate case final g?) await g.future;
    if (missing.contains(asset.split('/').last)) throw FlutterError('Unable to load asset: $asset');
    return ByteData.sublistView(Uint8List.fromList(audio(asset)));
  }
}

AyahCatalog fakeCatalog() {
  final b = ByteData(totalAyahs * 4);
  for (var i = 0; i < totalAyahs; i++) {
    b.setUint32(i * 4, 5000 + (i % 50 + 1) * 100, Endian.little);
  }
  return AyahCatalog(b);
}

AudioFiles tempFiles(FakeAssets assets) =>
    AudioFiles(cache: Directory('${Directory.systemTemp.createTempSync('annuur_test').path}/aayado'), read: assets.read);

/// Sug ilaa [test] run noqoto (shaqo async ah oo faylal dhab ah leh).
Future<void> until(bool Function() test, {String? reason}) async {
  final clock = Stopwatch()..start();
  while (!test()) {
    if (clock.elapsed > const Duration(seconds: 5)) throw StateError('Waqtigii waa dhaafay: ${reason ?? ''}');
    await Future<void>.delayed(const Duration(milliseconds: 1));
  }
}

String ayahOf(String path) => RegExp(r'(\d{6})\.ogg$').firstMatch(path)!.group(1)!;

/// Faylal xusuusta ku jira: tijaabooyinka shaashadda (FakeAsync) kaydka dhabta
/// ah ma isticmaali karaan.
class MemoryFiles implements AudioFiles {
  final ready = <String>{};
  AudioProblem? problem;

  @override
  Future<File> ensure(AyahAudio a) async {
    if (local(a) case final f?) return f;
    if (problem case final p?) throw AudioProblem(p.kind, ayah: a.ayah);
    ready.add(a.fileName);
    return local(a)!;
  }

  @override
  File? local(AyahAudio a) => ready.contains(a.fileName) ? File('${cache.path}/${a.fileName}') : null;
  @override
  Future<void> delete(AyahAudio a) async => ready.remove(a.fileName);
  @override
  Future<void> prune({int maxBytes = 0}) async {}
  @override
  Directory get cache => Directory('/ma-jiro/ayahs');
}
