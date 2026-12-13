#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
fixes = {
    'Dessois and Bertelin': 'Desmaison and Bertolin',
    'Leinster-Cobold': 'Leinster-Cobbold',
    'Leinster-Cobald': 'Leinster-Cobbold',
    'Edelman and Galley': 'Edelman and Gally',
    "Oven's viability": "Aubin's viability",
    'Vassarstein distance': 'Wasserstein distance',
    'Well, the other is full of': 'While the other is full of',
    'One has the ranches': 'One has the wrenches',
    'damage in material': 'damaged material',
    'fission\ninfusion': 'fission\nand fusion',
    'You know, have two batteries': 'You now have two batteries',
    'The effect of diversity': 'The effective diversity',
    'order queue': 'order q',
    "mathlet's": 'math lets',
    'If Q is': 'If q is',
    'or shaded dark': 'are shaded dark',
    'or shaded light': 'are shaded light',
    'hear a butt coming': 'hear a but coming',
    'Impairing things two at a time': 'Comparing things two at a time',
    'order-to-support diversity': 'order-two support diversity',
    'tires and the truck': 'tires on the truck',
    'off the charge for diversity': 'off the charts for diversity',
    'accessibility condition similarity': 'accessibility-conditioned similarity',
}
# Apply line-local substitutions, including the isolated fusion error.
fixes.pop('fission\ninfusion')
fixes['infusion, like our mitochondria'] = 'and fusion, like our mitochondria'
base = 'Why_Redundancy_Fails_and_Degeneracy_Survives'
prepared = []
for ext in ('.txt', '.vtt'):
    p = Path(base + ext)
    raw = p.read_bytes()
    s = raw.decode('utf-8')
    t = s
    count = 0
    for old, new in fixes.items():
        n = t.count(old)
        if n:
            t = t.replace(old, new)
            count += n
    assert re.findall(r'\r\n|\r|\n', s) == re.findall(r'\r\n|\r|\n', t)
    assert [l for l in s.splitlines() if '-->' in l] == [l for l in t.splitlines() if '-->' in l]
    prepared.append((p, raw, t.encode('utf-8'), count))
for p, raw, new, count in prepared:
    if raw != new:
        backup = p.with_name(p.name + '.bak')
        if not backup.exists():
            backup.write_bytes(raw)
        p.write_bytes(new)
    print(f'{p}: {count} corrections')
PY

