#!/usr/bin/env python3
"""114 suuradood -> 6236 aayadood oo app-ka gudihiisa gala.

    python3 tool/build_audio.py GALKA_SUURADAHA              # Android: Opus, 152 MB
    python3 tool/build_audio.py GALKA_SUURADAHA --iphone     # iPhone: AAC, 373 MB
    python3 tool/build_audio.py GALKA_SUURADAHA --surah 1 2  # suurado gaar ah

GALKA_SUURADAHA: 001.mp3 … 114.mp3, Sheekh Maxamuud Khaliil Al-Xusari, Al-Musxaf
Al-Murattal (https://surahquran.com/mp3/Al-Hussary/).

Xuduudaha aayadaha waxay ku jiraan `tool/ayah_times.json`; sida loo helay waxaa
ku qoran `docs/XAQIIJINTA_CODKA.md`. Waxay u shaqeeyaan faylashaas oo keliya.

Opus: 8.5 kbps, ilaa 6 kHz. Waxaa loo doortay si APK-gu u yaraado (cabbirrada
iyo tayadooda: isla dukumentiga). AVPlayer faylka .ogg ma furo, markaa iPhone-ku
AAC ayuu isticmaalaa. `ffmpeg` ayaa loo baahan yahay, iyo:
  - Android: libopus 1.6+ (`OPUS_LIB=/…/libopus.so.0`, eeg README)
  - iPhone: `fdkaac`
"""
import argparse
import array
import ctypes
import json
import os
import pathlib
import re
import struct
import subprocess
from concurrent.futures import ProcessPoolExecutor

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / 'assets/audio/ayahs'
RATE = 16000
FADE = RATE * 4 // 1000  # 4 ms: gooyntu yaanay "tik" samayn
OPUS_LIB = os.environ.get('OPUS_LIB', 'libopus.so.0')


def run(args, data=None, **env):
    return subprocess.run(args, input=data, capture_output=True, check=True, env=os.environ | env).stdout


def opus(pcm, out):
    run(['ffmpeg', '-y', '-v', 'error', '-f', 's16le', '-ar', str(RATE), '-ac', '1', '-i', '-', '-c:a', 'libopus',
         '-application', 'voip', '-b:a', '8500', '-cutoff', '6000', '-frame_duration', '60',
         '-map_metadata', '-1', '-page_duration', '5000000', out], pcm,
        # ffmpeg-ga nidaamku libopus-ka cusub ha isticmaalo.
        **({'LD_LIBRARY_PATH': os.path.dirname(OPUS_LIB)} if '/' in OPUS_LIB else {}))


def aac(pcm, out):
    run(['fdkaac', '-S', '-R', '--raw-channels', '1', '--raw-rate', str(RATE), '-p', '2', '-b', '18500', '-w', '7500',
         '-G', '2', '-o', out, '-'], pcm)


def surah(job):
    path, number, times, kind, encode = job
    pcm = array.array('h')
    pcm.frombytes(run(['ffmpeg', '-v', 'error', '-i', str(path), '-map', '0:a:0', '-ac', '1', '-ar', str(RATE), '-f', 's16le', '-']))
    for ayah, (start, end) in enumerate(times, 1):
        cut = pcm[start * RATE // 1000:end * RATE // 1000]
        assert len(cut) > RATE // 2, (number, ayah)
        for i in range(FADE):
            cut[i] = cut[i] * i // FADE
            cut[-1 - i] = cut[-1 - i] * i // FADE
        out = str(OUT / f'{number:03d}{ayah:03d}.{kind}')
        encode(cut.tobytes(), out)
        # Faylka la sameeyay dib u fur: dhererkiisu ma kii la gooyay baa?
        made = len(run(['ffmpeg', '-v', 'error', '-i', out, '-ar', str(RATE), '-f', 's16le', '-'])) // 2
        assert abs(made - len(cut)) < 2048, (out, made, len(cut))


def main():
    args = argparse.ArgumentParser()
    args.add_argument('source', type=pathlib.Path)
    args.add_argument('--iphone', action='store_true')
    args.add_argument('--surah', type=int, nargs='+', default=range(1, 115))
    args = args.parse_args()
    kind, encode = ('m4a', aac) if args.iphone else ('ogg', opus)
    if not args.iphone:
        version = ctypes.CDLL(OPUS_LIB).opus_get_version_string
        version.restype = ctypes.c_char_p
        found = tuple(map(int, re.findall(rb'\d+', version())[:2]))
        assert found >= (1, 6), f'libopus 1.6+ ayaa loo baahan yahay, waxaa jira {version().decode()} (OPUS_LIB, eeg README)'

    times = json.loads((ROOT / 'tool/ayah_times.json').read_text())
    assert len(times) == 114 and sum(map(len, times)) == 6236
    OUT.mkdir(parents=True, exist_ok=True)
    # Galku hal nooc oo keliya ha hayo: wax kasta oo ku jira app-ka ayay galaan.
    for old in OUT.glob('*.ogg' if args.iphone else '*.m4a'):
        old.unlink()
    with ProcessPoolExecutor() as pool:
        jobs = [(args.source / f'{n:03d}.mp3', n, t, kind, encode) for n, t in enumerate(times, 1) if n in args.surah]
        list(pool.map(surah, jobs))
    flat = [(end - start) * RATE // 1000 * 1000 // RATE for t in times for start, end in t]
    (ROOT / 'assets/audio/durations.bin').write_bytes(struct.pack(f'<{len(flat)}I', *flat))
    made = list(OUT.glob(f'*.{kind}'))
    print(f'{len(made)} aayadood, {sum(flat) / 3.6e6:.2f} saacadood, {sum(f.stat().st_size for f in made) / 1e6:.0f} MB')


if __name__ == '__main__':
    main()
