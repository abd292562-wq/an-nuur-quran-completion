import 'dart:io';

import 'package:an_nuur_quran/audio/audio_files.dart';
import 'package:an_nuur_quran/audio/problem.dart';
import 'package:an_nuur_quran/state/old_version.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

void main() {
  final catalog = fakeCatalog();
  late FakeAssets assets;
  late AudioFiles files;

  setUp(() {
    assets = FakeAssets();
    files = tempFiles(assets);
  });
  tearDown(() => files.cache.parent.deleteSync(recursive: true));

  test('Aayadda app-ka ayaa laga soo bixiyaa, hal mar', () async {
    final a = catalog.audio(1, 2);
    expect(files.local(a), isNull);
    final all = await Future.wait([files.ensure(a), files.ensure(a), files.ensure(a)]);
    await files.ensure(a);
    expect(all.map((f) => f.path).toSet(), {files.local(a)!.path});
    expect(all.first.readAsBytesSync(), FakeAssets.audio(a.asset));
    expect(assets.requests, ['001002.ogg']);
  });

  test('Koobi dhexda ku go\'ay lama isticmaalo', () async {
    final a = catalog.audio(1, 2);
    files.cache.createSync(recursive: true);
    File('${files.cache.path}/${a.fileName}.part').writeAsStringSync('nus');
    expect(files.local(a), isNull);
    expect((await files.ensure(a)).readAsBytesSync(), FakeAssets.audio(a.asset));
    expect(files.cache.listSync().length, 1);
  });

  test('Aayad maqan: khalad cad, mar dambena waa la isku dayi karaa', () async {
    final a = catalog.audio(1, 3);
    assets.missing.add(a.fileName);
    await expectLater(files.ensure(a), throwsA(const AudioProblem(ProblemKind.missing, ayah: 3)));
    assets.missing.clear();
    expect((await files.ensure(a)).existsSync(), isTrue);
  });

  test('Kaydka aan la qori karin: khalad, ma aha aamusnaan', () async {
    files.cache.parent.createSync(recursive: true);
    File(files.cache.path).writeAsStringSync('gal ma aha');
    await expectLater(files.ensure(catalog.audio(1, 2)), throwsA(isA<AudioProblem>()));
  });

  test('Nadiifinta kaydka: kuwa ugu da\'da weyn ayaa baxa', () async {
    for (var a = 1; a <= 5; a++) {
      (await files.ensure(catalog.audio(1, a))).setLastModifiedSync(DateTime(2027, 1, a));
    }
    final size = files.local(catalog.audio(1, 1))!.lengthSync();
    await files.prune(maxBytes: size * 2);
    expect([for (var a = 1; a <= 5; a++) files.local(catalog.audio(1, a)) != null], [false, false, false, true, true]);
  });

  test('Cusboonaysiinta 1.0.x iyo 1.1.x: wixii la soo dejiyay way baxaan, casharkiina wuu hadhaa', () async {
    SharedPreferences.setMockInitialValues({'downloads': '[]', 'playback_session': '{}', 'last_reciter': 'ayman_sowaid', 'last_surah': 1});
    final prefs = await SharedPreferences.getInstance();
    final root = files.cache.parent;
    final old = File('${root.path}/downloads/ayman_sowaid/001002.mp3')..createSync(recursive: true);
    final cached = File('${root.path}/audio/husary_mujawwad/001002.mp3')..createSync(recursive: true);
    final aac = File('${root.path}/ayahs/001002.m4a')..createSync(recursive: true); // 1.1.x
    await files.ensure(catalog.audio(1, 2));
    await removeOldVersionData(prefs, support: root, cache: root);
    expect((old.existsSync(), cached.existsSync(), aac.existsSync()), (false, false, false));
    expect(prefs.getKeys(), {'last_surah'});
    expect(files.local(catalog.audio(1, 2)), isNotNull);
    await removeOldVersionData(prefs, support: root, cache: root); // mar labaad: waxba
  });
}
