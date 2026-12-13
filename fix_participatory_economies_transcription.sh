#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
import shutil
fixes = {
 'saliva in urine specimens': 'saliva and urine specimens',
 'You tested the exact frequency': 'You test at the exact frequency',
 'perspective information gain': 'prospective information gain',
 'massive epistemic game': 'massive epistemic gain',
 'that smash TV': 'that smashed TV',
 'Root it to': 'Route it to',
 'phylaxine': 'Flyxion',
 'what the other calls': 'what the author calls',
 'data surf': 'data serf',
 'say no to the censors': 'say no to the sensors',
}
prepared = []
for ext in ('txt', 'vtt'):
    p = Path('Paying_People_for_Everyday_Science.' + ext)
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
        backup = p.with_suffix(p.suffix + '.bak')
        if not backup.exists():
            shutil.copy2(p,backup)
        p.write_bytes(new)
    print(f'{p}: {count} replacements')
PY

