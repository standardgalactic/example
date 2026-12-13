#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
fixes = {
    "Flechon's": "Flyxion's",
    'corporate dragging software': 'corporate tracking software',
    'a strip bolt': 'a stripped bolt',
    'Roll one': 'Role one',
    'roll two': 'role two',
    'Roll two': 'Role two',
    'roll three': 'role three',
    'Roll three': 'Role three',
    'a holdup structure': 'a hold-up structure',
    "You can't see your challenge.": "You can't see or challenge it.",
    'that meta program': 'that Meta program',
}
prepared = []
for ext in ('txt', 'vtt'):
    p = Path('Your_Keystrokes_Are_Training_Your_Replacement.' + ext)
    old = p.read_bytes()
    new = old
    count = 0
    for a,b in fixes.items():
        a,b = a.encode(),b.encode()
        count += new.count(a)
        new = new.replace(a,b)
    assert re.findall(rb'\r\n|\r|\n',old) == re.findall(rb'\r\n|\r|\n',new)
    assert [l for l in old.splitlines() if b' --> ' in l] == [l for l in new.splitlines() if b' --> ' in l]
    prepared.append((p,old,new,count))
for p,old,new,count in prepared:
    if old != new:
        backup = p.with_name(p.name + '.bak')
        if not backup.exists():
            backup.write_bytes(old)
        p.write_bytes(new)
    print(f'{p}: {count} replacements')
PY
