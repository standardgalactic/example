#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
fixes = {
    'acryl physical': 'actual physical',
    'Polachek-Kinchen': 'Pollaczek–Khinchine',
    'Breyer': 'Brier',
    'V-mon': 'V-min',
    'Leontia of structure': 'Leontief structure',
    'mapped the swap': 'mapped the swamp',
    'causal providence': 'causal provenance',
    'physical capture root': 'physical capture route',
    'resolve a cue': 'resolve a queue',
    'formerly known as hysteresis': 'formally known as hysteresis',
    'raw material it has fed': 'raw material it is fed',
    'Live at the consensus.': 'Look at the consensus.',
}
prepared = []
for ext in ('txt', 'vtt'):
    p = Path('Profit_Without_the_Burden_of_Proof.' + ext)
    old = p.read_bytes()
    new = old.decode('utf-8')
    count = 0
    for a, b in fixes.items():
        count += new.count(a)
        new = new.replace(a, b)
    new = new.encode('utf-8')
    assert re.findall(rb'\r\n|\r|\n', old) == re.findall(rb'\r\n|\r|\n', new)
    assert [l for l in old.splitlines() if b'-->' in l] == [l for l in new.splitlines() if b'-->' in l]
    prepared.append((p, old, new, count))
for p, old, new, count in prepared:
    if old != new:
        backup = p.with_suffix(p.suffix + '.bak')
        if not backup.exists():
            backup.write_bytes(old)
        p.write_bytes(new)
    print(f'{p.name}: {count} replacements')
PY

