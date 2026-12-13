#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
fixes = {
    'Flaikashan': 'Flyxion',
    'Dario Amodai': 'Dario Amodei',
    'Matt Pills': 'mattpilz',
    'Upbeat Sparrow': 'UpbeatSparrow',
    'Russian-bought farms': 'Russian bot farms',
    'reliable signal of confidence': 'reliable signal of competence',
    'practical, real-world confidence': 'practical, real-world competence',
    'CREP': 'C_rep',
    'CVER': 'C_ver',
    "It is absolutely no direct": "It has absolutely no direct",
}
plans = []
for ext in ('txt', 'vtt'):
    p = Path('Nobody_Trusts_a_Signal_Anyone_Can_Fake.' + ext)
    old = p.read_bytes()
    new = old
    count = 0
    for a, b in fixes.items():
        a, b = a.encode(), b.encode()
        count += new.count(a)
        new = new.replace(a, b)
    assert re.findall(rb'\r\n|\r|\n', old) == re.findall(rb'\r\n|\r|\n', new)
    assert [l for l in old.splitlines() if b'-->' in l] == [l for l in new.splitlines() if b'-->' in l]
    plans.append((p, old, new, count))
for p, old, new, count in plans:
    if old != new:
        backup = p.with_name(p.name + '.bak')
        if not backup.exists():
            backup.write_bytes(old)
        p.write_bytes(new)
    print(f'{p}: {count} replacements')
PY

