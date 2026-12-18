"""Crash a streaming uploader and race two independent cleanup processes."""
import hashlib
from pathlib import Path
import subprocess as sp
import sys


def digest(root):
    return {p: hashlib.sha256(p.read_bytes()).digest() for p in root.rglob('*')
            if p.is_file() and p.name not in ('.lock', 'upload.part')}


for case in ('retry', 'race'):
    root = Path(sys.argv[1]) / ('web-' + case)
    root.mkdir(mode=0o700)
    cmd = ['lua5.1', 'tests/test_media_web.lua', str(root)]
    with sp.Popen(cmd + ['interrupt'], stdin=sp.PIPE, stdout=sp.PIPE) as writer:
        try:
            assert writer.stdout.readline() == b'ready\n'
            before = digest(root)
            assert before and (root / 'upload.part').stat().st_size > 0
            sp.run(cmd + ['busy'], check=True, timeout=10)
        finally:
            writer.kill()
            writer.wait(timeout=10)
    if case == 'race':
        contenders = [sp.Popen(cmd + ['race'], stdout=sp.PIPE) for _ in range(2)]
        results = [p.communicate(timeout=10)[0].strip() for p in contenders]
        assert all(p.returncode == 0 for p in contenders)
        assert sorted(results) == [b'lost', b'won'], results
        assert digest(root) == before
        sp.run(cmd + ['verify'], check=True)
    else:
        sp.run(cmd + ['retry'], check=True)
    print('PASS interrupted MP3 upload:', case)
