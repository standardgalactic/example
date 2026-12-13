#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
import shutil
rules = {
    'Flakeson': 'Flyxion',
    'Fyaxson': 'Flyxion',
    'Inflection makes': 'Flyxion makes',
    'Justin Tozzi': 'Justin Tosi',
    'CPU threshing': 'CPU thrashing',
    'arrests your squirreling': 'arrests your scrolling',
    'maps perfectly under the economic reality': 'maps perfectly onto the economic reality',
    'The Economist Amartya Sen': 'the economist Amartya Sen',
    'The moment of view count determines': 'The moment a view count determines',
    'screams the reader': 'screams at the reader',
    'visibility overuse': 'visibility over use',
}
rules = {k.encode(): v.encode() for k,v in rules.items()}
pattern = re.compile(b'|'.join(re.escape(k) for k in sorted(rules,key=len,reverse=True)))
plans=[]
for ext in ('txt','vtt'):
    p=Path('Why_Visibility_Is_Not_Capability.'+ext)
    old=p.read_bytes()
    new,n=pattern.subn(lambda m:rules[m.group()],old)
    assert re.findall(rb'\r\n|\r|\n',old)==re.findall(rb'\r\n|\r|\n',new)
    assert [l for l in old.splitlines() if b' --> ' in l]==[l for l in new.splitlines() if b' --> ' in l]
    plans.append((p,new,n))
for p,new,n in plans:
    if n:
        backup=p.with_name(p.name+'.bak')
        if not backup.exists(): shutil.copy2(p,backup)
        p.write_bytes(new)
    print(f'{p}: {n} replacements')
PY

