#!/usr/bin/env python3
"""Furayaasha Apple hubi ka hor inta aan app-ka la dhisin.

    ASC_KEY_ID=… ASC_ISSUER_ID=… ASC_KEY_P8=… python3 tool/apple_check.py com.tusaale.app

Team ID-ga wuxuu ku qoraa $GITHUB_OUTPUT. Furaha ma daabaco, maktabad dibadeedna
looma dhiibo: saxiixa `openssl` ayaa sameeya.
"""
import base64
import json
import os
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request

API = 'https://api.appstoreconnect.apple.com/v1/'
NAMES = ('ASC_KEY_ID', 'ASC_ISSUER_ID', 'ASC_KEY_P8')


def stop(text):
    # `::error::` GitHub bogga natiijada dusheeda ayuu ku qoraa.
    print(f'::error::{text} Eeg docs/TESTFLIGHT.md.')
    sys.exit(1)


def b64(data):
    return base64.urlsafe_b64encode(data).rstrip(b'=').decode()


def raw_signature(der):
    """ECDSA P-256: DER (30 … 02 r 02 s) -> 64 byte oo r‖s ah, sida JWT u rabto."""
    at, parts = 2, []
    for _ in range(2):
        assert der[at] == 2
        size = der[at + 1]
        parts.append(int.from_bytes(der[at + 2:at + 2 + size], 'big').to_bytes(32, 'big'))
        at += 2 + size
    return b''.join(parts)


def token(key_id, issuer, pem, now=None):
    now = int(now or time.time())
    head = {'alg': 'ES256', 'kid': key_id, 'typ': 'JWT'}
    body = {'iss': issuer, 'iat': now, 'exp': now + 600, 'aud': 'appstoreconnect-v1'}
    text = '.'.join(b64(json.dumps(part, separators=(',', ':')).encode()) for part in (head, body))
    with tempfile.NamedTemporaryFile() as f:  # 0600
        f.write(pem.encode())
        f.flush()
        made = subprocess.run(['openssl', 'dgst', '-sha256', '-sign', f.name], input=text.encode(), capture_output=True)
    if made.returncode:
        stop('ASC_KEY_P8 lama akhriyi karo: faylka .p8 oo dhan koobi ka dheh, BEGIN ilaa END.')
    return f'{text}.{b64(raw_signature(made.stdout))}'


def get(path, auth, **query):
    request = urllib.request.Request(f'{API}{path}?{urllib.parse.urlencode(query)}', headers={'Authorization': f'Bearer {auth}'})
    try:
        with urllib.request.urlopen(request, timeout=30) as reply:
            return json.load(reply)['data']
    except urllib.error.HTTPError as e:
        try:
            codes = ', '.join(x.get('code', '') for x in json.load(e)['errors'])
        except (ValueError, KeyError):
            codes = ''
        if e.code == 401:
            stop(f'Apple furaha way diidday (401 {codes}): ASC_KEY_ID, ASC_ISSUER_ID ama ASC_KEY_P8 mid baa khaldan, ama furaha waa la joojiyay.')
        if e.code == 403:
            stop(f'Furuhu awood kuma filna (403 {codes}): waa in uu "Admin" yahay, heshiisyada Apple-na la aqbalay.')
        stop(f'Apple waxay soo celisay {e.code} {codes}.')


def main():
    bundle = sys.argv[1]
    values = [os.environ.get(name, '').strip() for name in NAMES]
    if missing := [name for name, value in zip(NAMES, values) if not value]:
        stop(f'GitHub Secrets kuma jiraan: {", ".join(missing)}.')
    key_id, issuer, pem = values
    auth = token(key_id, issuer, pem + '\n')
    ids = [x for x in get('bundleIds', auth, **{'filter[identifier]': bundle, 'limit': 200}) if x['attributes']['identifier'] == bundle]
    if not ids:
        stop(f'Bundle ID "{bundle}" Apple kama diiwaan gashana (tallaabada 1).')
    if not [x for x in get('apps', auth, **{'filter[bundleId]': bundle, 'limit': 200}) if x['attributes']['bundleId'] == bundle]:
        stop('App-ka App Store Connect laguma abuurin (tallaabada 2).')
    if out := os.environ.get('GITHUB_OUTPUT'):
        with open(out, 'a') as f:
            f.write(f'team={ids[0]["attributes"]["seedId"]}\n')
    print('Furayaasha, Bundle ID-ga iyo app-ku waa sax.')


if __name__ == '__main__':
    main()
