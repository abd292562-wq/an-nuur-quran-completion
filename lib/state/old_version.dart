import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

/// Noocyadii 1.0.x codka internet-ka ayay ka soo dejin jireen, 1.1.x-na AAC ayay
/// isticmaali jireen. Faylashaas lama isticmaalo: kaydka taleefanka ka bannee.
Future<void> removeOldVersionData(SharedPreferences prefs, {required Directory support, required Directory cache}) async {
  for (final key in ['downloads', 'playback_session', 'last_reciter']) {
    if (prefs.containsKey(key)) await prefs.remove(key);
  }
  for (final dir in [Directory('${support.path}/downloads'), Directory('${cache.path}/audio'), Directory('${cache.path}/ayahs')]) {
    try {
      if (dir.existsSync()) await dir.delete(recursive: true);
    } on FileSystemException {
      // Mar dambe ayaa la isku dayi doonaa.
    }
  }
}
