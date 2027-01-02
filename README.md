# An-Nuur Quran Completion

App dhageysi iyo ku celcelin Qur'aan ah (Flutter, Android iyo iOS), Af-Soomaali, login la'aan.

Codka Sheekh Maxamuud Khaliil Al-Xusari (Al-Musxaf Al-Murattal) oo dhan app-ka ayuu ku dhex jiraa: 114 suuradood, 6236 aayadood, 42.5 saacadood. Internet looma baahna.

## Shaqada: 2 qaybood

| Qayb | Marxaladaha dukumentiga | Xaalad |
|---|---|---|
| **1** | 1 Aasaaska iyo UI, 2 Xulashada casharka, 3 Qaariyiinta iyo metadata | ✅ |
| **2** | 4 Player iyo repeat, 5 Offline, 6 QA iyo release | ✅ Android. iOS: waa la dhisay, simulator-kana waa lagu tijaabiyay (1.1.1); saxiixa Apple ayaa ka dhiman |

## Qaab-dhismeedka

```
lib/
  core/      theme (midabbada, farta), qoraalka Soomaaliga (l10n/strings.dart), laysinnada
  data/      114-ka suuradood, qaariga (Al-Xusari), qoraalka Qur'aanka
  models/    Surah, AyahAudio, Lesson, AyahRange
  audio/     AyahCatalog (dhererka aayadaha), AudioFiles (codka app-ka ka soo bixi)
  player/    PlaySequence (xeerka ku celcelinta), PlayerController, AudioEngine, ogeysiiska nidaamka
  state/     casharka, meesha dhageysigu marayo
  screens/   home, ayah, repeat, player
  widgets/   qaybaha la wadaago
assets/      codka (audio/ayahs, 152 MB), dhererkiisa, qoraalka iyo farta Qur'aanka, laysinnada
tool/        build_audio.py: 114 suuradood -> 6236 aayadood (ayah_times.json)
brand/       astaanta (SVG) iyo icon.mjs oo dhammaan cabbirrada sameeya
docs/        xaqiijinta xogta iyo codka, sawirrada
```

### Sida dhageysigu u shaqeeyo

- **Tirinta:** `PlaySequence` waa liis dhageysi ah (0, 1, 2 ...). Jeerka, aayadda iyo wareegga lambarkaas oo keliya ayaa laga xisaabiyaa, markaa hakad ama buffering tirada ma khaldi karaan.
- **Codka:** aayad kasta waa fayl `assets/audio/ayahs/SSSAAA.ogg` ah (Opus; iPhone-ka `.m4a`, AAC). Android asset-ku fayl ma aha, markaa aayadda la dhageysanayo iyo 5-ta xigta waxaa loo koobiyeeyaa kayd ku meelgaar ah (ugu badnaan 100 MB), halkaas ayaana laga ciyaaraa. 100 jeer oo la dhageysto hal koobi ayaa ku filan.
- **Cusboonaysiinta 1.0.x:** faylashii hore ee la soo dejiyay way tirtirmaan (`state/old_version.dart`); casharkii u dambeeyay wuu hadhaa.
- **Kaydinta:** SharedPreferences (casharka, meesha la marayo). Dukumentigu SQLite/Hive ayuu soo jeediyay; xogtani waa yar tahay oo raadin uma baahna.

## Orodsiinta

Flutter 3.50.3.

```bash
flutter pub get
```

```bash
flutter test
```

```bash
flutter build apk --release --target-platform android-arm,android-arm64 --split-debug-info=build/symbols
```

## Codka dib u samee

Codku git kuma jiro (repo-gu waa furan yahay). App-ku isaga la'aantiis ma dhismo, markaa marka hore samee. `ffmpeg` iyo libopus 1.6 ayuu u baahan yahay, iyo 2.4 GB oo la soo dejiyo.

```bash
tool/fetch_audio.sh surah
```

```bash
git clone --depth 1 -b v1.6.1 https://github.com/xiph/opus && cmake -S opus -B opus/b -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON && cmake --build opus/b
```

```bash
OPUS_LIB="$PWD/opus/b/libopus.so.0" python3 tool/build_audio.py surah
```

iPhone-ka: `python3 tool/build_audio.py surah --iphone` (`fdkaac` ayuu u baahan yahay, opus maya). Galku hal nooc oo keliya ayuu hayaa.

Amarka hore wuxuu hubiyaa in faylasha websiteku ay yihiin kuwii la kala gooyay (`tool/source.sha256`).

`tool/ayah_times.json` waxay u shaqaysaa faylasha <https://surahquran.com/mp3/Al-Hussary/> oo keliya. Duubis kale xuduudo cusub ayay u baahan tahay: eeg `docs/XAQIIJINTA_CODKA.md`.

Haddii codka la beddelo app hore loo rakibay, `aayado` ee `lib/main.dart` magac cusub sii, si koobiyadii hore aan loo isticmaalin.

## iPhone

iPhone-ka Mac ayaa lagu dhisaa. Mac la'aan: GitHub > *Actions* > *iPhone* > *Run workflow* (`.github/workflows/ios.yml`). Wuxuu sameeyaa laba shay:

1. App-ka wuxuu ku tijaabiyaa iPhone simulator, codka dhabta ah iyo waqti dhab ah (`integration_test/app_test.dart`).
2. Wuxuu dhisaa nooca release-ka oo hubiyaa waxa ku jira. Haddii repo-gu *private* yahay `.ipa`-na wuxuu geliyaa *Releases*. Repo furan ma geliyo, sababtoo ah codka oo dhan ayaa ku jira.

Codka marka hore Linux ayaa lagu sameeyaa, kadibna waa la kaydiyaa: mar labaad dib looma sameeyo ilaa script-ka ama xuduuduhu isbeddelaan.

`.ipa`-gaasi **saxiix ma leh**, markaa iPhone dhab ah toos uguma degayo. iPhone-nada dhabta ah waxaa lagu gaadhaa TestFlight: [docs/TESTFLIGHT.md](docs/TESTFLIGHT.md). Furayaasha Apple waxaa la geliyaa *GitHub Secrets*, koodhka marnaba ha gelin.

## Dukaannada

Android-ku waa ku dhawaad 171 MB, markaa xadka 200 MB ee Google Play wuu ka hooseeyaa. iPhone-ku waa ku dhawaad 400 MB (xadka App Store waa 4 GB).

## Saxiixa

Furaha ha beddelin inta tijaabadu socoto: APK cusub kii hore ma dul degi doono.

`android/test-signing.keystore` waa fure tijaabo oo keliya, si APK-yada tijaabada ahi isugu dul degaan. Git kuma jiro: qofkii haystaa wuxuu samayn karaa APK kan dul dega. Nuqulka zip-ka ah ayuu ku jiraa. Play Store: samee fure gaar ah oo ku qor `android/key.properties` (git kuma jiro).
