#!/usr/bin/env python3
"""114 suuradood -> 6236 aayadood oo app-ka gudihiisa gala.

    python3 tool/build_audio.py GALKA_SUURADAHA [SUURAD …]   # suurado gaar ah oo keliya

GALKA_SUURADAHA: 001.mp3 … 114.mp3, Sheekh Maxamuud Khaliil Al-Xusari, Al-Musxaf
Al-Murattal (https://surahquran.com/mp3/Al-Hussary/).

Xuduudaha aayadaha waxay ku jiraan `tool/ayah_times.json`; sida loo helay waxaa
ku qoran `docs/XAQIIJINTA_CODKA.md`. Waxay u shaqeeyaan faylashaas oo keliya.

Cod kasta: AAC-LC, mono, 16 kHz. Duubista asalka ahi 8 kHz wax ka sarreeya ma
laha, markaa 16 kHz waa ku filan yahay. 18.5 kbps waxaa loo doortay si APK-gu
400 MiB uga yaraado; 24 kbps wuu ka tayo fiican yahay (app-ka +113 MB). Waxaa loo baahan yahay
`ffmpeg` iyo `fdkaac`.
"""
import array
import hashlib
import json
import pathlib
import struct
import subprocess
import sys
from concurrent.futures import ProcessPoolExecutor

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / 'assets/audio/ayahs'
RATE = 16000
BITRATE = 18500
FADE = RATE * 4 // 1000  # 4 ms: gooyntu yaanay "tik" samayn


def run(args, data=None):
    return subprocess.run(args, input=data, capture_output=True, check=True).stdout


def surah(job):
    path, number, times = job
    pcm = array.array('h')
    # cpuflags 0: processor kasta isla bytes-ka ha ka soo baxaan. SIMD-gu wuu kala
    # duwan yahay (±1/32768), markaa sumaddu ma iswaafaqi lahayn.
    pcm.frombytes(run(['ffmpeg', '-v', 'error', '-cpuflags', '0', '-i', str(path), '-map', '0:a:0', '-ac', '1', '-ar', str(RATE), '-f', 's16le', '-']))
    for ayah, (start, end) in enumerate(times, 1):
        cut = pcm[start * RATE // 1000:end * RATE // 1000]
        assert len(cut) > RATE // 2, (number, ayah)
        for i in range(FADE):
            cut[i] = cut[i] * i // FADE
            cut[-1 - i] = cut[-1 - i] * i // FADE
        run(['fdkaac', '-S', '-R', '--raw-channels', '1', '--raw-rate', str(RATE), '-p', '2', '-b', str(BITRATE), '-w', '7500',
             '-G', '2', '-o', str(OUT / f'{number:03d}{ayah:03d}.m4a'), '-'], cut.tobytes())


def fingerprint():
    """Sumadda codka oo dhan: `mdat` keliya, sababtoo ah faylku taariikh ayuu sitaa."""
    total = hashlib.sha256()
    for f in sorted(OUT.glob('*.m4a')):
        data, at = f.read_bytes(), 0
        while at < len(data):
            size, kind = struct.unpack('>I4s', data[at:at + 8])
            if kind == b'mdat':
                total.update(f.name.encode() + data[at + 8:at + size])
            at += size
    return total.hexdigest()


def main():
    source = pathlib.Path(sys.argv[1])
    times = json.loads((ROOT / 'tool/ayah_times.json').read_text())
    assert len(times) == 114 and sum(map(len, times)) == 6236
    OUT.mkdir(parents=True, exist_ok=True)
    with ProcessPoolExecutor() as pool:
        only = {int(a) for a in sys.argv[2:]} or range(1, 115)
        jobs = [(source / f'{n:03d}.mp3', n, t) for n, t in enumerate(times, 1) if n in only]
        list(pool.map(surah, jobs))
    flat = [(end - start) * RATE // 1000 * 1000 // RATE for t in times for start, end in t]
    (ROOT / 'assets/audio/durations.bin').write_bytes(struct.pack(f'<{len(flat)}I', *flat))
    size = sum(f.stat().st_size for f in OUT.glob('*.m4a'))
    print(f'{len(flat)} aayadood, {sum(flat) / 3.6e6:.2f} saacadood, {size / 1e6:.0f} MB')
    print('sumad', fingerprint())


if __name__ == '__main__':
    main()
