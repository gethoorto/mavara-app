"""Writes feed.json, the signed file that Mavara reads. Runs only in the workflows of this repository."""
import base64
import datetime
import hashlib
import json
import os
import pathlib
import re
import subprocess
import sys
import tempfile
import urllib.error
import urllib.request

REPO = os.environ['GITHUB_REPOSITORY']
FILES = {'windows': 'Mavara-Windows.exe', 'ubuntu': 'Mavara-Ubuntu-24.04.deb', 'mac': 'Mavara-macOS.dmg'}
LANGUAGES = {'فارسی': 'fa', 'english': 'en', 'русский': 'ru', '中文': 'zh'}


def get(url, accept='application/vnd.github+json'):
    r = urllib.request.Request(url, headers={'Authorization': 'Bearer ' + os.environ['GH_TOKEN'], 'Accept': accept, 'User-Agent': 'mavara-feed'})
    return urllib.request.urlopen(r, timeout=300)


def notes(body):
    """Lines below a heading with the name of a language; without a heading it is Persian"""
    out, now = {}, 'fa'
    for line in (body or '').splitlines():
        head = re.sub(r'^[#\s]+', '', line).strip().lower()
        if line.startswith('#'):
            now = LANGUAGES.get(head)
        elif line.strip() and now:
            out.setdefault(now, []).append(line.strip())
    return {k: '\n'.join(v[:6]) for k, v in out.items()}


def release():
    try:
        r = json.load(get(f'https://api.github.com/repos/{REPO}/releases/latest'))
    except urllib.error.HTTPError as e:
        if e.code == 404:
            return None
        raise
    version = r['tag_name'].lstrip('v')
    if not re.fullmatch(r'\d+\.\d+\.\d+', version):
        sys.exit(f'نام نسخه باید مثل 1.2.0 باشد، نه {r["tag_name"]}')
    out = {'version': version, 'notes': notes(r['body']), 'page': r['html_url']}
    assets = {a['name']: a for a in r['assets']}
    for system, name in FILES.items():
        if a := assets.get(name):
            h = hashlib.sha256()
            with get(a['url'], 'application/octet-stream') as f:
                while block := f.read(1 << 20):
                    h.update(block)
            out[system] = {'name': f'Mavara-{version}{pathlib.Path(name).suffix}', 'url': a['browser_download_url'], 'sha256': h.hexdigest(), 'size': a['size']}
    if not any(s in out for s in FILES):
        sys.exit('در این نسخه هیچ فایل نصبی نیست: ' + '، '.join(FILES.values()))
    return out


def message():
    e = lambda n: os.environ.get(n, '').strip()
    if e('REMOVE') == 'true':
        return None
    text = {l: e('TEXT_' + l.upper()) for l in ('fa', 'en', 'ru', 'zh')}
    text = {l: t for l, t in text.items() if t}
    if not text:
        sys.exit('متن پیام خالی است')
    if max(map(len, text.values())) > 400:
        sys.exit('متن پیام باید کوتاه‌تر از ۴۰۰ حرف باشد')
    link = e('LINK')
    if link and not link.startswith('https://'):
        sys.exit('لینک باید با https:// شروع شود')
    now = datetime.datetime.now(datetime.timezone.utc)
    until = now + datetime.timedelta(days=int(e('DAYS') or 7))
    title = {'fa': e('TITLE')} if e('TITLE') else {}
    return {'id': now.strftime('%Y%m%d%H%M%S'), 'title': title, 'text': text, 'link': link, 'until': until.strftime('%Y-%m-%dT%H:%M:%SZ')}


def signed(payload):
    data = json.dumps(payload, ensure_ascii=False).encode()
    with tempfile.TemporaryDirectory() as d:
        key, text = pathlib.Path(d, 'k'), pathlib.Path(d, 't')
        key.touch(0o600)
        key.write_text(os.environ['NEWS_KEY'])
        text.write_bytes(data)
        sig = subprocess.run(['openssl', 'pkeyutl', '-sign', '-rawin', '-inkey', key, '-in', text], check=True, capture_output=True).stdout
    b = lambda x: base64.b64encode(x).decode()
    return json.dumps({'payload': b(data), 'sig': b(sig)}) + '\n'


feed = pathlib.Path('feed.json')
old = json.loads(base64.b64decode(json.loads(feed.read_text())['payload'])) if feed.exists() else {'release': None, 'message': None}
new = {**old, sys.argv[1]: {'message': message, 'release': release}[sys.argv[1]]()}
feed.write_text(signed(new))
print(json.dumps(new, ensure_ascii=False, indent=2))
