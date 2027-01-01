import '../../audio/problem.dart';

/// Dhammaan qoraalka Af-Soomaaliga ee app-ka, hal meel.
abstract final class S {
  static const appName = 'An-Nuur Quran Completion';
  static const brand = 'An-Nuur';
  static const product = 'Quran Completion';

  // ---------------------------------------------------------------- Guud
  static const back = 'Dib u noqo';
  static const next = 'Sii wad';
  static const cancel = 'Ka noqo';
  static const ok = 'Haa, dooro';
  static String step(int n, int of) => 'Tallaabada $n ee $of';
  static String ayahs(int n) => n == 1 ? '1 aayad' : '${number(n)} aayadood';
  static String times(int n) => n == 1 ? '1 jeer' : '${number(n)} jeer';
  static String rounds(int n) => n == 1 ? '1 wareeg' : '${number(n)} wareeg';

  /// 12345 -> "12,345".
  static String number(int n) =>
      '$n'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');

  static String range(int start, int end) => start == end ? 'Aayadda $start' : 'Aayadaha $start–$end';

  // ---------------------------------------------------------------- Home
  static const homeTitle = 'Dooro suuradda aad\nku celcelinayso';
  static const searchHint = 'Raadi magac ama lambar';
  static const clearSearch = 'Tirtir raadinta';
  static const lastLesson = 'Casharkii u dambeeyay';
  static const continueLesson = 'Sii wad';
  static const sources = 'Ilaha iyo ruqsadaha';
  static const allSurahs = 'Suuradaha';
  static String noResults(String q) => 'Suurad la mid ah “$q” lama helin';
  static const noResultsHint = 'Isku day magaca oo gaaban, ama lambarka suuradda (1–114).';

  // ---------------------------------------------------------------- Aayadaha
  static const start = 'Bilow';
  static const end = 'Dhammaad';
  static const pickStart = 'Taabo aayadda aad ka bilaabayso';
  static const pickEnd = 'Hadda taabo aayadda aad ku joojinayso';
  static const rangeReady = 'Waad beddeli kartaa: taabo Bilow ama Dhammaad';
  static const nothingChosen = 'Weli lama dooran';
  static const wholeSurah = 'Suuradda oo dhan';
  static const typeNumber = 'Qor lambarka';
  static String endBeforeStart(int start) => 'Dhammaadku kama horrayn karo bilowga (aayadda $start)';
  static String numberBetween(int min, int max) => 'Geli tiro u dhaxaysa $min iyo $max';
  static String ayahLabel(int n) => 'Aayadda $n';
  static const ayahStart = 'bilowga';
  static const ayahEnd = 'dhammaadka';
  static const ayahInside = 'waa la doortay';

  // ---------------------------------------------------------------- Ku celcelin
  static const repeatTitle = 'Ku celcelinta';
  static const ayahRepeat = 'Aayad kasta';
  static const ayahRepeatHint = 'Inta jeer ee aayad walba la akhriyo';
  static const lessonRepeat = 'Casharka oo dhan';
  static const lessonRepeatHint = 'Inta wareeg ee casharka la soo celiyo';
  static const less = 'Ka dhin';
  static const more = 'Ku dar';
  static const howItPlays = 'Sida loo ciyaarayo';
  static String total(int plays) => 'Wadar: ${number(plays)} dhageysi';
  static const change = 'Beddel';
  static const startListening = 'Bilow Dhageysiga';

  static const continueListening = 'Sii wad Dhageysiga';
  static String estimate(String time) => 'Ku dhawaad $time';

  /// 95 daqiiqo -> "1 saac 35 daqiiqo".
  static String length(Duration d) {
    final minutes = (d.inSeconds / 60).round();
    if (minutes < 1) return 'hal daqiiqo ka yar';
    if (minutes < 60) return '$minutes daqiiqo';
    final hours = minutes ~/ 60, rest = minutes % 60;
    return rest == 0 || hours >= 24 ? '${number(hours)} saacadood' : '$hours saac $rest daqiiqo';
  }

  /// 65 ilbiriqsi -> "1:05".
  static String clock(Duration d) {
    final s = d.inSeconds;
    final mmss = '${s ~/ 60 % 60}'.padLeft(s >= 3600 ? 2 : 1, '0');
    return '${s >= 3600 ? '${s ~/ 3600}:' : ''}$mmss:${'${s % 60}'.padLeft(2, '0')}';
  }

  // ---------------------------------------------------------------- Dhageysiga
  static const closePlayer = 'Xir shaashadda';
  static const restart = 'Ka bilow bilowga';
  static const restartTitle = 'Casharka dib ma uga bilowdaa?';
  static const restartBody = 'Tirada ku celcelinta eber ayay ka bilaabmaysaa.';
  static const play = 'Dhageyso';
  static const pause = 'Hakad geli';
  static const nextAyah = 'Aayadda xigta';
  static const previousAyah = 'Aayadda hore';
  static const seekLabel = 'Meesha aayadda';
  static const ayahCounter = 'Jeerka';
  static const roundCounter = 'Wareegga';
  static String of(int n, int total) => '$n ee $total';
  static const lesson = 'Casharka';
  static String remaining(Duration d) => '${length(d)} ayaa hadhay';
  static const loadingAudio = 'Codka ayaa la diyaarinayaa…';
  static const closeLesson = 'Casharka xir';

  static const finishedTitle = 'Casharka waad dhammaysay';
  static const finishedBlessing = 'Allaha kaa aqbalo.';
  static const replay = 'Dib u dhageyso';
  static const newLesson = 'Cashar cusub';

  // ---------------------------------------------------------------- Khaladaadka
  static const retry = 'Isku day mar kale';

  static String problemTitle(ProblemKind k, int? ayah) => switch (k) {
        ProblemKind.missing => ayah == null ? 'Codka lama helin' : 'Codka aayadda $ayah lama helin',
        ProblemKind.storageFull => 'Kaydka taleefanku wuu buuxaa',
        ProblemKind.unplayable => 'Codkan lama furi karo',
      };

  static String problemHint(ProblemKind k, {bool canSkip = false}) => switch (k) {
        ProblemKind.missing => 'App-ku aayadda kama boodin. Mar kale isku day${canSkip ? ', ama u gudub aayadda xigta' : ''}.',
        ProblemKind.storageFull => 'Wax ka tirtir taleefanka, kadib isku day mar kale.',
        ProblemKind.unplayable => 'Isku day mar kale.',
      };
}
