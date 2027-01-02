# Xaqiijinta codka (nooca 1.2.0, 2 Jannaayo 2027)

App-ka waxaa ku dhex jira codka Sheekh Maxamuud Khaliil Al-Xusari oo keliya: Al-Musxaf Al-Murattal, riwaayada Xafs ee Caasim.

| | |
|---|---|
| Isha | <https://surahquran.com/mp3/Al-Hussary/> (faylasha: `cdn.mp3quran.net/audio/mahmoud-husary/r1/`) |
| Asalka | 114 fayl, MP3 128 kbps, 42.8 saac |
| Android (1.2.0) | 6236 fayl, hal aayad kasta, Opus mono 8.5 kbps ilaa 6 kHz, 42.5 saac, 152 MB |
| iPhone | Isla 6236-da fayl, AAC-LC mono 16 kHz 18.5 kbps, 373 MB |

Mulkiiluhu laptop-kiisa (`Documents\sheekh xusari`) ayuu marka hore ka codsaday. Lama gaari karin, markaa isaga ayaa bogga kore soo diray.

## Ruqsadda

Mulkiiluhu 30 Disembar 2026 ayuu sheekada ku sheegay in uu ruqsad u hayo duubista. **Warqad lama arag**, hadalkaasina wuxuu ku saabsanaa duubistii hore (Mujawwad, EveryAyah). Ka hor intaan dukaan la gelin, hubi in ruqsaddu ay daboolayso duubistan Murattal ah ee mp3quran.net iyo in app-ka lagu dhex daro.

## Sida suuradaha aayado loogu kala gooyay

Erey iyo waqti midna lama qiyaasin:

1. Duubista aayad-aayadda ah ee EveryAyah (`Husary_64kbps`) waa isla duubistan. Aayad kasta codkeeda ayaa suuradda dhexdeeda laga raadiyay (cross-correlation), bilowga iyo dhammaadkuna halkaas ayay ka yimaadeen. 107 suuradood dhib la'aan ayay isugu dhigmeen.
2. 7 suuradood (3, 21, 23, 28, 31, 38, 59) meelo duubistu ka duwan tahay ayay lahaayeen. DTW iyo dhageysi mashiin ayaa lagu xalliyay.
3. Tixraacu ku dhawaad 170 meelood wuxuu ka goynayay wax yar ka dib bilowga aayadda xigta. Waxaa loo celiyay aamusnaanta ka horreysa (tusaale 10:50 «قُلْ» iyo 16:107 «ذَٰلِكَ» way ka go'nayeen).

Xuduudaha: `tool/ayah_times.json`. Codka: `tool/build_audio.py`.

Kombiyuutarro kala duwan bytes isku mid ah kama soo baxaan (FFmpeg xisaabtiisu processor-ka ayay ku xiran tahay), laakiin xuduudaha, dhererka iyo tayadu waa isku mid. Markaa isha ayaa hash lagu hubiyaa (`tool/source.sha256`), fayl kastana dhererkiisa.

### Cabbirka iyo tayada

Waxaa lagu cabbiray PESQ (heerka caalamiga ah ee tayada codka, 1–4.6) 32–48 aayadood oo nasiib ah, iyo mashiinka cod-aqoonsiga oo dhageystay 90 aayadood.

| Hab | Codka oo dhan | PESQ | Aqoonsiga |
|---|---|---|---|
| AAC 24 kbps | 480 MB | 4.26 | |
| AAC 18.5 kbps (1.1.x, iPhone) | 373 MB | 4.00 | 90/90, 0.971 |
| Opus 1.6, 12 kbps | 214 MB | 3.69 | |
| Opus 1.6, 11 kbps | 195 MB | 3.48 | 90/90, 0.971 |
| **Opus 1.6, 8.5 kbps (1.2.0)** | **152 MB** | **3.04** | **90/90, 0.971** |
| Opus 1.6, 7 kbps | 123 MB | 2.56 | |
| Opus 1.4, 8 kbps | 136 MB | 2.80 | |
| HE-AAC 10 kbps | 209 MB | 3.25 | |

8.5 kbps waxaa loo doortay si app-ku aad ugu yaraado. Mashiinku aayadaha sidii hore ayuu u gartaa, laakiin tayada codku way ka hoosaysaa 1.1.1, qofna weli ma dhageysan. Mid ka cad: `-b:a` ee `tool/build_audio.py` ka dhig 11000 (+45 MB).

## Hubinta

| Hubin | Natiijo |
|---|---|
| Faylasha iyo dhererkooda | 6236/6236, mid kastana waa la furay (`test/lesson_test.dart` mar kasta wuu hubiyaa) |
| Gooyntu aamusnaan ma ku dhacdaa | 6118/6122. 2 waa la saxay. 15:83 waa aamusnaan gaaban (0.4 s). 37:151–152 sheekhu neef la'aan ayuu isku xiray |
| Dhageysi mashiin (`tarteel-ai/whisper-base-ar-quran`) | 606/606 waa aayaddii saxda ahayd. Waxaa ku jira aayadda 1aad iyo tan ugu dambaysa ee suurad kasta, 21 oo dhan, 120-ka dhererkoodu ugu shaki badnaa, iyo 150 nasiib ah. Faylasha Opus ee 1.2.0: 240/240, isku ekaan 0.976 (AAC: 0.977) |
| Dhammaadka aayadaha mashiinku ku kala go'ay | 70/70 waa dhan yihiin |
| Tayada AAC marka loo eego asalka (60 aayadood) | Farqiga 0–4 kHz waa ≤0.4 dB, 4–6 kHz ku dhawaad 2.5 dB, 6–8 kHz 1.5 dB. Duubista asalku 8 kHz wax ka sarreeya ma laha |
| Codka sheekha (aqoonsi cod) | 21:83–112 waa Al-Xusari (eeg hoos) |

**5,630-ka aayadood ee kale codkooda mashiin ma dhageysan, qofna weli ma dhageysan.** Goynta 21:83–112 hubinta aamusnaanta kuma jirto, laakiin dhageysiga mashiinka way ku jirtaa. Mashiinku ma hubiyo tajwiidka.

## Waxa macallinku u baahan yahay in uu ogaado

- **21:83–112:** faylka website-ka qaybtan waa duubis kale oo isla sheekha ah, "echo" leh. Aqoonsiga codku wuxuu siiyay 0.70–0.75 isku ekaan (isla sheekha: 0.77, qaariyiinta kale: ≤0.40).
- **28:76:** sheekhu bilowga aayadda («إِنَّ قَارُونَ كَانَ») wuu ku celiyay. Isku daygii hore (8.4 s) app-ka kuma jiro.
- **37:151–152:** isku xiran ayaa loo akhriyay («لَيَقُولُونَ وَلَدَ ٱللَّهُ»). Goyntu waa dhexda xiriirka.
- **Isticaadada iyo basmalada:** bilowga suuradaha laguma darin; aayadda 1aad ayaa laga bilaabayaa. Al-Faatixa basmaladu waa aayad, wayna ku jirtaa.
- Suurado yar oo si dhan loo dhageysto: 10, 16, 21, 28, 37, 59.

Duubisyadii nooca 1.0.0 (Mujawwad iyo Sheekh Ayman Suwayd) app-ka way ka baxeen.
