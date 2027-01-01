import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

const _files = {
  "Codka Qur'aanka": 'Codka-Al-Xusari',
  "Qoraalka Qur'aanka": 'Quran-text-CC-BY-4.0',
  "Farta Qur'aanka (KFGQPC)": 'KFGQPC-UthmanicHafs',
  'Farta Amiri': 'Amiri-OFL',
  'Farta Figtree': 'Figtree-OFL',
};

/// Ilaha iyo laysinnada bogga "Ilaha iyo ruqsadaha" (Home, hoosta liiska).
void registerLicenses() => LicenseRegistry.addLicense(() async* {
      for (final MapEntry(:key, :value) in _files.entries) {
        yield LicenseEntryWithLineBreaks([key], await rootBundle.loadString('assets/licenses/$value.txt'));
      }
    });
