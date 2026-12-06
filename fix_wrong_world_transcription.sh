#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
python3 - <<'PY'
from pathlib import Path
import re
fixes = {
    'Fleishen': 'Flyxion',
    'Fikeson': 'Flyxion',
    'gob-like computational genius': 'godlike computational genius',
    'super-cheat parcels': 'super-cheap parcels',
    'devoted strictly to you fetching': 'devoted strictly to fetching',
    'Gene Lave': 'Jean Lave',
    'Eddie N. Wenger': 'Etienne Wenger',
    'suspend those massive resources': 'spend those massive resources',
}
outputs = []
for ext in ('txt', 'vtt'):
    p = Path('Why_the_Best_Infrastructure_Is_Bad_for_Business.' + ext)
    raw = p.read_bytes()
    s = raw.decode('utf-8')
    t = s
    n = 0
    for a,b in fixes.items():
        n += t.count(a)
        t = t.replace(a,b)
    assert re.findall(r'\r\n|\r|\n',s) == re.findall(r'\r\n|\r|\n',t)
    assert [l for l in s.splitlines() if '-->' in l] == [l for l in t.splitlines() if '-->' in l]
    outputs.append((p,raw,t.encode('utf-8'),n))
for p,raw,new,n in outputs:
    if raw != new:
        bak = Path(str(p)+'.bak')
        if not bak.exists(): bak.write_bytes(raw)
        p.write_bytes(new)
    print(f'{p}: {n} corrections')
PY

