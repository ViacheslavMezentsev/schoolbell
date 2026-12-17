"""Public GitHub downloads only; no router access or installation."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request

REPO = 'ViacheslavMezentsev/schoolbell'
API = 'https://api.github.com/repos/' + REPO + '/releases'
BUNDLE = re.compile(r'schoolbell-v([0-9]+\.[0-9]+\.[0-9]+)-openwrt-19\.07\.9-ramips-mt76x8-mipsel_24kc\.zip')
KEY = 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIx3m3rW3V/cGoky340p6Vtc/68wwGwnzVDNP2RSX+gd'
MAX_ZIP = 64 * 1024 * 1024


def emit(**event):
    print(json.dumps(event, ensure_ascii=False), flush=True)


def safe_url(url):
    parsed = urllib.parse.urlsplit(url)
    if (parsed.scheme != 'https' or parsed.username or parsed.password or parsed.port not in (None, 443)
            or parsed.hostname not in ('api.github.com', 'github.com', 'release-assets.githubusercontent.com', 'objects.githubusercontent.com')):
        raise ValueError('Недопустимый адрес загрузки GitHub')
    return url


class Redirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        safe_url(newurl)
        return super().redirect_request(req, fp, code, msg, headers, newurl)


def fetch(url, maximum, target=None, progress=lambda *a: None):
    request = urllib.request.Request(safe_url(url), headers={
        'User-Agent': 'Schoolbell-Setup-Wizard',
        'Accept': 'application/vnd.github+json' if url.startswith(API) else 'application/octet-stream'})
    try:
        with urllib.request.build_opener(Redirect).open(request, timeout=20) as response:
            safe_url(response.url)
            length = int(response.headers.get('Content-Length', 0))
            if length > maximum:
                raise ValueError('Файл превышает допустимый размер')
            data = bytearray()
            with target.open('xb') if target else tempfile.TemporaryFile() as output:
                count = 0
                started = time.monotonic()
                while True:
                    if time.monotonic() - started > 300:
                        raise TimeoutError("download deadline")
                    block = response.read(64 * 1024)
                    if not block:
                        break
                    count += len(block)
                    if count > maximum:
                        raise ValueError('Файл превышает допустимый размер')
                    output.write(block)
                    if not target:
                        data.extend(block)
                    progress(count, length)
                if length and count != length:
                    raise ValueError('Загрузка оборвалась. Повторите скачивание.')
            return bytes(data)
    except urllib.error.HTTPError as error:
        if error.code in (403, 429):
            raise ValueError('GitHub ограничил запросы. Повторите позже или выберите локальный ZIP.') from error
        if error.code == 404:
            raise ValueError('Файл или выпуск недоступен на GitHub. Обновите список.') from error
        raise ValueError('GitHub вернул HTTP ' + str(error.code) + '. Повторите позже.') from error
    except (urllib.error.URLError, TimeoutError, ConnectionError) as error:
        raise ValueError('Нет связи с GitHub или истекло время ожидания. Проверьте Интернет; локальный ZIP доступен.') from error


def release_rows(releases, preview=False):
    if not isinstance(releases, list):
        raise ValueError('Неожиданный ответ GitHub')
    rows = []
    for release in releases:
        if release.get('draft') or (release.get('prerelease') and not preview):
            continue
        assets = release.get('assets', [])
        names = [a.get('name') for a in assets]
        if len(names) != len(set(names)):
            continue
        by_name = {a['name']: a for a in assets}
        if not {'SHA256SUMS', 'SHA256SUMS.sig'} <= by_name.keys():
            continue
        for name, asset in by_name.items():
            match = BUNDLE.fullmatch(name)
            if not match or release.get('tag_name') != 'v' + match[1] or not 0 < asset.get('size', 0) <= MAX_ZIP:
                continue
            selected = {n: by_name[n]['browser_download_url'] for n in (name, 'SHA256SUMS', 'SHA256SUMS.sig')}
            prefix = 'https://github.com/' + REPO + '/releases/download/' + release['tag_name'] + '/'
            if any(url != prefix + n for n, url in selected.items()):
                continue
            rows.append(dict(name=name, version=match[1], preview=bool(release.get('prerelease')),
                             size=asset['size'], urls=selected, description=str(release.get('body') or '')[:12000],
                             label='Школьник ' + match[1] + (' · предварительный' if release.get('prerelease') else '') +
                             ' · %.1f МиБ' % (asset['size'] / 1048576)))
    return sorted(rows, key=lambda x: tuple(map(int, x['version'].split('.'))), reverse=True)


def discover(preview=False, get=fetch):
    releases = []
    for page in range(1, 6):
        batch = json.loads(get(API + '?per_page=100&page=' + str(page), 4 * 1024 * 1024))
        if not isinstance(batch, list):
            raise ValueError('Неожиданный ответ GitHub')
        releases.extend(batch)
        if len(batch) < 100:
            break
    return release_rows(releases, preview)


def verify_signature(folder):
    # Trust the key shipped with the wizard, never one downloaded with a release.
    with tempfile.TemporaryDirectory(prefix='schoolbell-verify-') as temp:
        allowed = Path(temp) / 'allowed-signers'
        allowed.write_text('schoolbell-release namespaces="schoolbell-release" ' + KEY + '\n', encoding='ascii')
        signature = Path(temp) / 'signature'
        # OpenSSH 8.2 does not accept CRLF armor produced by Windows OpenSSH.
        # Only ASCII armor line endings change; the signed SHA256SUMS bytes stay exact.
        signature.write_bytes((folder / 'SHA256SUMS.sig').read_bytes().replace(b'\r\n', b'\n'))
        try:
            result = subprocess.run(['ssh-keygen', '-Y', 'verify', '-f', str(allowed), '-I', 'schoolbell-release',
                                     '-n', 'schoolbell-release', '-s', str(signature)],
                                    input=(folder / 'SHA256SUMS').read_bytes(), capture_output=True, timeout=20,
                                    creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
        except FileNotFoundError as error:
            raise ValueError('Для подписи нужен OpenSSH Client Windows (ssh-keygen). Локальный ZIP можно выбрать отдельно.') from error
        if result.returncode:
            raise ValueError('Подпись выпуска не подтверждена. Файл не будет выбран для установки.')


def signed_digest(folder, name, verifier=verify_signature):
    for file, limit in (('SHA256SUMS', 65536), ('SHA256SUMS.sig', 16384)):
        path = folder / file
        if path.is_symlink() or not path.is_file() or not 0 < path.stat().st_size <= limit:
            raise ValueError('Отсутствует или повреждена подпись/список сумм')
    verifier(folder)
    sums = {}
    for line in (folder / 'SHA256SUMS').read_text(encoding='ascii').splitlines():
        match = re.fullmatch(r'([0-9a-f]{64})  ([A-Za-z0-9][A-Za-z0-9._-]*)', line)
        if not match or match[2] in sums:
            raise ValueError('Повреждён список контрольных сумм')
        sums[match[2]] = match[1]
    if name not in sums:
        raise ValueError('Выбранный ZIP отсутствует в подписанном списке')
    return sums[name]


def validate(folder, name, wizard, verifier=verify_signature, inspector=None):
    digest = signed_digest(folder, name, verifier)
    path = folder / name
    if path.is_symlink() or not path.is_file() or path.stat().st_size > MAX_ZIP:
        raise ValueError('Повреждён файл в кэше')
    if hashlib.sha256(path.read_bytes()).hexdigest() != digest:
        raise ValueError('Контрольная сумма ZIP не совпадает')
    if inspector is None:
        from zip_worker import inspect
        inspector = inspect
    try:
        doc = inspector(path, wizard)
    except ValueError as error:
        if 'newer wizard' in str(error):
            raise ValueError('Для этого комплекта нужна более новая версия мастера.') from error
        raise ValueError('Архив не прошёл проверку содержимого: ' + str(error)) from error
    if doc['version'] != BUNDLE.fullmatch(name)[1]:
        raise ValueError('Версия внутри ZIP не совпадает с выпуском')
    return dict(path=str(path.resolve()), version=doc['version'], sha256=digest)


def download(row, cache, wizard, get=fetch, verifier=verify_signature, inspector=None, scratch=None):
    name = row['name']
    if not BUNDLE.fullmatch(name):
        raise ValueError('Неподдерживаемое имя комплекта')
    prefix = 'https://github.com/' + REPO + '/releases/download/v' + BUNDLE.fullmatch(name)[1] + '/'
    if row['urls'] != {n: prefix + n for n in (name, 'SHA256SUMS', 'SHA256SUMS.sig')}:
        raise ValueError('Некорректный источник выпуска')
    cache = Path(cache); cache.mkdir(parents=True, exist_ok=True)
    work = Path(scratch) if scratch else cache
    work.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='.download-', dir=work) as temporary:
        stage = Path(temporary)
        for n, limit in (('SHA256SUMS', 65536), ('SHA256SUMS.sig', 16384)):
            get(row['urls'][n], limit, stage / n)
        digest = signed_digest(stage, name, verifier)
        destination = cache / digest
        if destination.is_dir() and not destination.is_symlink():
            try:
                return validate(destination, name, wizard, verifier, inspector)
            except (ValueError, OSError):
                pass
        get(row['urls'][name], MAX_ZIP, stage / name,
            lambda done, total: emit(progress=done, total=total))
        checked = validate(stage, name, wizard, verifier, inspector)
        # Atomic promotion only after all checks. Unique generation avoids overwriting an in-use ZIP.
        if destination.exists():
            destination = cache / (digest + '-' + stage.name[len('.download-'):])
        published = stage / 'verified'
        published.mkdir()
        for item in stage.iterdir():
            if item.is_file():
                shutil.copyfile(item, published / item.name)
        published.rename(destination)
        checked['path'] = str((destination / name).resolve())
        return checked


def cached(cache, wizard, errors=None):
    rows = []
    for folder in sorted(Path(cache).glob('*')):
        if not folder.is_dir() or folder.is_symlink() or folder.name.startswith('.'):
            continue
        for archive in folder.glob('schoolbell-v*-openwrt-*.zip'):
            if not BUNDLE.fullmatch(archive.name):
                continue
            try:
                row = validate(folder, archive.name, wizard)
                row['label'] = 'Школьник ' + row['version'] + ' · проверенный кэш'
                rows.append(row)
            except (ValueError, OSError, subprocess.SubprocessError) as error:
                if errors is not None:
                    errors.append(archive.name + ': ' + str(error))
                continue
    return rows


def main():
    import worker_job
    worker_job.attach()
    parser = argparse.ArgumentParser()
    parser.add_argument('action', choices=('list', 'download', 'cache'))
    parser.add_argument('--cache', required=True)
    parser.add_argument('--wizard', required=True)
    parser.add_argument('--preview', action='store_true')
    parser.add_argument('--scratch')
    args = parser.parse_args()
    try:
        if args.action == 'list':
            emit(releases=discover(args.preview))
        elif args.action == 'cache':
            errors = []
            emit(cached=cached(args.cache, args.wizard, errors), warnings=errors)
        else:
            import sys
            row = json.loads(sys.stdin.buffer.readline(65536))
            emit(ready=download(row, args.cache, args.wizard, scratch=args.scratch))
    except Exception as error:
        emit(error=str(error)); return 1
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
