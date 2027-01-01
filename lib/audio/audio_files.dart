import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart' show rootBundle;

import '../models/ayah_audio.dart';
import 'problem.dart';

/// Codka app-ka ku dhex jira, oo mashiinka codka loogu diyaariyo fayl ahaan.
///
/// Android asset-ku fayl ma aha, markaa aayadda la dhageysanayo waxaa loo
/// koobiyeeyaa [cache]. Internet lama isticmaalo.
class AudioFiles {
  AudioFiles({required this.cache, Future<ByteData> Function(String asset)? read}) : _read = read ?? rootBundle.load;

  /// Nidaamku waa tirtiri karaa: aayaddu app-ka ayay mar kasta ka soo baxaysaa.
  final Directory cache;

  final Future<ByteData> Function(String asset) _read;
  final _running = <String, Future<File>>{};

  File _file(AyahAudio a) => File('${cache.path}/${a.fileName}');

  /// Faylka diyaarka ah, haddii hore loo koobiyeeyay.
  File? local(AyahAudio a) => _file(a).existsSync() ? _file(a) : null;

  /// Wuxuu tuuraa [AudioProblem].
  Future<File> ensure(AyahAudio a) async =>
      local(a) ??
      await _running.putIfAbsent(
        a.fileName,
        // `{}`: `remove` Future ayuu soo celiyaa; `=>` isaga ayuu sugi lahaa.
        () => _copy(a).whenComplete(() {
          _running.remove(a.fileName);
        }),
      );

  Future<File> _copy(AyahAudio a) async {
    final ByteData data;
    try {
      data = await _read(a.asset);
    } on FlutterError {
      throw AudioProblem(ProblemKind.missing, ayah: a.ayah);
    }
    // `.part`: app-ka oo dhexda lagu dilo fayl nus ah kama tago.
    final part = File('${_file(a).path}.part');
    try {
      await part.parent.create(recursive: true);
      await part.writeAsBytes(Uint8List.sublistView(data));
      return await part.rename(_file(a).path);
    } on FileSystemException catch (e) {
      // ENOSPC = 28; EDQUOT = 122 (Linux/Android), 69 (iOS).
      final full = const {28, 122, 69}.contains(e.osError?.errorCode);
      throw AudioProblem(full ? ProblemKind.storageFull : ProblemKind.unplayable, ayah: a.ayah);
    }
  }

  Future<void> delete(AyahAudio a) async {
    if (local(a) case final f?) await f.delete();
  }

  /// Kaydka ku meelgaarka ah yaanu ka badnaan [maxBytes]: kuwa ugu da'da weyn
  /// ayaa baxaya.
  Future<void> prune({int maxBytes = 100 * 1024 * 1024}) async {
    if (!cache.existsSync()) return;
    try {
      final files = [
        await for (final e in cache.list())
          if (e is File) (file: e, stat: await e.stat()),
      ]..sort((a, b) => b.stat.modified.compareTo(a.stat.modified));
      var sum = 0;
      for (final (:file, :stat) in files) {
        sum += stat.size;
        if (sum > maxBytes) await file.delete();
      }
    } on FileSystemException {
      // Nadiifintu waa ikhtiyaari; mar kale ayay dhacaysaa.
    }
  }
}
