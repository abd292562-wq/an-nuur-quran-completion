# Xaqiijinta codka (nooca 1.1.0, 1 Jannaayo 2027)

App-ka waxaa ku dhex jira codka Sheekh Maxamuud Khaliil Al-Xusari oo keliya: Al-Musxaf Al-Murattal, riwaayada Xafs ee Caasim.

| | |
|---|---|
| Isha | <https://surahquran.com/mp3/Al-Hussary/> (faylasha: `cdn.mp3quran.net/audio/mahmoud-husary/r1/`) |
| Asalka | 114 fayl, MP3 128 kbps, 42.8 saac |
| App-ka | 6236 fayl, hal aayad kasta, AAC-LC mono 16 kHz 18.5 kbps, 42.5 saac, 373 MB |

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

Tayadu waxay ku xiran tahay `BITRATE`. 18.5 kbps waxaa loo doortay si APK-gu u yaraado (ka yar 400 MiB). 24 kbps wuu ka fiican yahay (4–6 kHz: 1.35 dB), app-kuse wuxuu noqonayaa 113 MB ka weyn.

## Hubinta

| Hubin | Natiijo |
|---|---|
| Faylasha iyo dhererkooda | 6236/6236, mid kastana waa la furay (`test/lesson_test.dart` mar kasta wuu hubiyaa) |
| Gooyntu aamusnaan ma ku dhacdaa | 6118/6122. 2 waa la saxay. 15:83 waa aamusnaan gaaban (0.4 s). 37:151–152 sheekhu neef la'aan ayuu isku xiray |
| Dhageysi mashiin (`tarteel-ai/whisper-base-ar-quran`) | 606/606 waa aayaddii saxda ahayd. Waxaa ku jira aayadda 1aad iyo tan ugu dambaysa ee suurad kasta, 21 oo dhan, 120-ka dhererkoodu ugu shaki badnaa, iyo 150 nasiib ah |
| Dhammaadka aayadaha mashiinku ku kala go'ay | 70/70 waa dhan yihiin |
| Tayada marka loo eego asalka (60 aayadood) | Farqiga 0–4 kHz waa ≤0.4 dB, 4–6 kHz ku dhawaad 2.5 dB, 6–8 kHz 1.5 dB. Duubista asalku 8 kHz wax ka sarreeya ma laha |
| Codka sheekha (aqoonsi cod) | 21:83–112 waa Al-Xusari (eeg hoos) |

**5,630-ka aayadood ee kale codkooda mashiin ma dhageysan, qofna weli ma dhageysan.** Goynta 21:83–112 hubinta aamusnaanta kuma jirto, laakiin dhageysiga mashiinka way ku jirtaa. Mashiinku ma hubiyo tajwiidka.

## Waxa macallinku u baahan yahay in uu ogaado

- **21:83–112:** faylka website-ka qaybtan waa duubis kale oo isla sheekha ah, "echo" leh. Aqoonsiga codku wuxuu siiyay 0.70–0.75 isku ekaan (isla sheekha: 0.77, qaariyiinta kale: ≤0.40).
- **28:76:** sheekhu bilowga aayadda («إِنَّ قَارُونَ كَانَ») wuu ku celiyay. Isku daygii hore (8.4 s) app-ka kuma jiro.
- **37:151–152:** isku xiran ayaa loo akhriyay («لَيَقُولُونَ وَلَدَ ٱللَّهُ»). Goyntu waa dhexda xiriirka.
- **Isticaadada iyo basmalada:** bilowga suuradaha laguma darin; aayadda 1aad ayaa laga bilaabayaa. Al-Faatixa basmaladu waa aayad, wayna ku jirtaa.
- Suurado yar oo si dhan loo dhageysto: 10, 16, 21, 28, 37, 59.

Duubisyadii nooca 1.0.0 (Mujawwad iyo Sheekh Ayman Suwayd) app-ka way ka baxeen.
