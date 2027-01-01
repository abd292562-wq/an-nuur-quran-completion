import '../models/surah.dart';

/// 114-ka suuradood sida ay mushafka u kala horreeyaan (Xafs / tirinta Kuufi):
/// 6236 aayadood.
///
/// Tirada iyo magacyada Carabiga waxaa la barbardhigay `quran-json` 3.1.2 iyo
/// `quran-meta` 7.1.0 (eeg `docs/XAQIIJINTA_XOGTA.md` iyo
/// `test/surahs_test.dart`). Magacyada Soomaaliga: An-Nuur Online.
const int surahCount = 114;
const int totalAyahs = 6236;

const List<Surah> surahs = [
  Surah(1, 'Al-Faatiha', 'الفاتحة', 7),
  Surah(2, 'Al-Baqara', 'البقرة', 286),
  Surah(3, 'Aal-Cimraan', 'آل عمران', 200),
  Surah(4, 'An-Nisaa', 'النساء', 176),
  Surah(5, "Al-Maa'ida", 'المائدة', 120),
  Surah(6, 'Al-Ancaam', 'الأنعام', 165),
  Surah(7, 'Al-Acraaf', 'الأعراف', 206),
  Surah(8, 'Al-Anfaal', 'الأنفال', 75),
  Surah(9, 'At-Tawba', 'التوبة', 129),
  Surah(10, 'Yuunus', 'يونس', 109),
  Surah(11, 'Huud', 'هود', 123),
  Surah(12, 'Yuusuf', 'يوسف', 111),
  Surah(13, 'Ar-Racd', 'الرعد', 43),
  Surah(14, 'Ibraahiim', 'إبراهيم', 52),
  Surah(15, 'Al-Xijr', 'الحجر', 99),
  Surah(16, 'An-Naxl', 'النحل', 128),
  Surah(17, 'Al-Israa', 'الإسراء', 111),
  Surah(18, 'Al-Kahf', 'الكهف', 110),
  Surah(19, 'Maryam', 'مريم', 98),
  Surah(20, 'Daahaa', 'طه', 135),
  Surah(21, 'Al-Anbiyaa', 'الأنبياء', 112),
  Surah(22, 'Al-Xajj', 'الحج', 78),
  Surah(23, "Al-Mu'minuun", 'المؤمنون', 118),
  Surah(24, 'An-Nuur', 'النور', 64),
  Surah(25, 'Al-Furqaan', 'الفرقان', 77),
  Surah(26, 'Ash-Shucaraa', 'الشعراء', 227),
  Surah(27, 'An-Naml', 'النمل', 93),
  Surah(28, 'Al-Qasas', 'القصص', 88),
  Surah(29, 'Al-Cankabuut', 'العنكبوت', 69),
  Surah(30, 'Ar-Ruum', 'الروم', 60),
  Surah(31, 'Luqmaan', 'لقمان', 34),
  Surah(32, 'As-Sajda', 'السجدة', 30),
  Surah(33, 'Al-Axzaab', 'الأحزاب', 73),
  Surah(34, "Saba'", 'سبأ', 54),
  Surah(35, 'Faadir', 'فاطر', 45),
  Surah(36, 'Yaasiin', 'يس', 83),
  Surah(37, 'As-Saaffaat', 'الصافات', 182),
  Surah(38, 'Saad', 'ص', 88),
  Surah(39, 'Az-Zumar', 'الزمر', 75),
  Surah(40, 'Ghaafir', 'غافر', 85),
  Surah(41, 'Fussilat', 'فصلت', 54),
  Surah(42, 'Ash-Shuuraa', 'الشورى', 53),
  Surah(43, 'Az-Zukhruf', 'الزخرف', 89),
  Surah(44, 'Ad-Dukhaan', 'الدخان', 59),
  Surah(45, 'Al-Jaathiya', 'الجاثية', 37),
  Surah(46, 'Al-Axqaaf', 'الأحقاف', 35),
  Surah(47, 'Muxammad', 'محمد', 38),
  Surah(48, 'Al-Fatx', 'الفتح', 29),
  Surah(49, 'Al-Xujuraat', 'الحجرات', 18),
  Surah(50, 'Qaaf', 'ق', 45),
  Surah(51, 'Ad-Dhaariyaat', 'الذاريات', 60),
  Surah(52, 'At-Tuur', 'الطور', 49),
  Surah(53, 'An-Najm', 'النجم', 62),
  Surah(54, 'Al-Qamar', 'القمر', 55),
  Surah(55, 'Ar-Raxmaan', 'الرحمن', 78),
  Surah(56, 'Al-Waaqica', 'الواقعة', 96),
  Surah(57, 'Al-Xadiid', 'الحديد', 29),
  Surah(58, 'Al-Mujaadala', 'المجادلة', 22),
  Surah(59, 'Al-Xashr', 'الحشر', 24),
  Surah(60, 'Al-Mumtaxana', 'الممتحنة', 13),
  Surah(61, 'As-Saff', 'الصف', 14),
  Surah(62, 'Al-Jumca', 'الجمعة', 11),
  Surah(63, 'Al-Munaafiquun', 'المنافقون', 11),
  Surah(64, 'At-Taghaabun', 'التغابن', 18),
  Surah(65, 'At-Talaaq', 'الطلاق', 12),
  Surah(66, 'At-Taxriim', 'التحريم', 12),
  Surah(67, 'Al-Mulk', 'الملك', 30),
  Surah(68, 'Al-Qalam', 'القلم', 52),
  Surah(69, 'Al-Xaaqqa', 'الحاقة', 52),
  Surah(70, 'Al-Macaarij', 'المعارج', 44),
  Surah(71, 'Nuux', 'نوح', 28),
  Surah(72, 'Al-Jinn', 'الجن', 28),
  Surah(73, 'Al-Muzzammil', 'المزمل', 20),
  Surah(74, 'Al-Muddaththir', 'المدثر', 56),
  Surah(75, 'Al-Qiyaama', 'القيامة', 40),
  Surah(76, 'Al-Insaan', 'الإنسان', 31),
  Surah(77, 'Al-Mursalaat', 'المرسلات', 50),
  Surah(78, "An-Naba'", 'النبأ', 40),
  Surah(79, 'An-Naazicaat', 'النازعات', 46),
  Surah(80, 'Cabasa', 'عبس', 42),
  Surah(81, 'At-Takwiir', 'التكوير', 29),
  Surah(82, 'Al-Infidaar', 'الانفطار', 19),
  Surah(83, 'Al-Mudaffifiin', 'المطففين', 36),
  Surah(84, 'Al-Inshiqaaq', 'الانشقاق', 25),
  Surah(85, 'Al-Buruuj', 'البروج', 22),
  Surah(86, 'At-Daariq', 'الطارق', 17),
  Surah(87, 'Al-Aclaa', 'الأعلى', 19),
  Surah(88, 'Al-Ghaashiya', 'الغاشية', 26),
  Surah(89, 'Al-Fajr', 'الفجر', 30),
  Surah(90, 'Al-Balad', 'البلد', 20),
  Surah(91, 'Ash-Shams', 'الشمس', 15),
  Surah(92, 'Al-Layl', 'الليل', 21),
  Surah(93, 'Ad-Duxaa', 'الضحى', 11),
  Surah(94, 'Ash-Sharx', 'الشرح', 8),
  Surah(95, 'At-Tiin', 'التين', 8),
  Surah(96, 'Al-Calaq', 'العلق', 19),
  Surah(97, 'Al-Qadr', 'القدر', 5),
  Surah(98, 'Al-Bayyina', 'البينة', 8),
  Surah(99, 'Az-Zalzala', 'الزلزلة', 8),
  Surah(100, 'Al-Caadiyaat', 'العاديات', 11),
  Surah(101, 'Al-Qaarica', 'القارعة', 11),
  Surah(102, 'At-Takaathur', 'التكاثر', 8),
  Surah(103, 'Al-Casr', 'العصر', 3),
  Surah(104, 'Al-Humaza', 'الهمزة', 9),
  Surah(105, 'Al-Fiil', 'الفيل', 5),
  Surah(106, 'Quraysh', 'قريش', 4),
  Surah(107, 'Al-Maacuun', 'الماعون', 7),
  Surah(108, 'Al-Kawthar', 'الكوثر', 3),
  Surah(109, 'Al-Kaafiruun', 'الكافرون', 6),
  Surah(110, 'An-Nasr', 'النصر', 3),
  Surah(111, 'Al-Masad', 'المسد', 5),
  Surah(112, 'Al-Ikhlaas', 'الإخلاص', 4),
  Surah(113, 'Al-Falaq', 'الفلق', 5),
  Surah(114, 'An-Naas', 'الناس', 6),
];

Surah surahByNumber(int n) => surahs[n - 1];

final List<int> _firstAyah = () {
  var sum = 0;
  return [for (final s in surahs) (sum += s.ayahs) - s.ayahs];
}();

/// Booska aayadda ee mushafka oo dhan: 0 (1:1) ilaa 6235 (114:6).
int ayahIndex(int surah, int ayah) => _firstAyah[surah - 1] + ayah - 1;

/// Raadin: lambar, magac Soomaali ama magac Carabi (xarakaadka iyo hamsada
/// waa la iska indho tiraa).
List<Surah> searchSurahs(String query) {
  final q = _fold(query);
  if (q.isEmpty) return surahs;
  final n = int.tryParse(q);
  if (n != null) {
    return [for (final s in surahs) if ('${s.number}'.startsWith('$n')) s];
  }
  return [for (final s in surahs) if (_fold(s.name).contains(q) || _fold(s.arabic).contains(q)) s];
}

String _fold(String v) {
  final b = StringBuffer();
  for (final r in v.trim().toLowerCase().runes) {
    if (r >= 0x660 && r <= 0x669) {
      b.write(r - 0x660); // ٠-٩
    } else if ((r >= 0x64B && r <= 0x65F) || r == 0x670 || r == 0x640) {
      continue; // xarakaad, tatwiil
    } else {
      b.write(switch (String.fromCharCode(r)) {
        'أ' || 'إ' || 'آ' || 'ٱ' => 'ا',
        'ى' => 'ي',
        'ة' => 'ه',
        'x' => 'h', // "Rahman" iyo "Raxmaan"
        "'" || '’' || '‘' || '`' || '-' || ' ' => '',
        final c => c,
      });
    }
  }
  // Shaqallada dheer: "Fatiha" iyo "Faatiha" waa isku mid.
  return b.toString().replaceAllMapped(RegExp(r'([aeiou])\1+'), (m) => m[1]!);
}
