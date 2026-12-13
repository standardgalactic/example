#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PYCODE'
from pathlib import Path
import re
rules = {'Frickson': 'Flyxion', 'inflections paper': "in Flyxion's paper", 'Florexia': 'Flyxion', 'Chang': 'Cheng', 'Vivald': 'Vivalt', 'audio hodcast': 'audio podcast', 'surfer farms': 'server farms', 'diffuse a bomb': 'defuse a bomb', 'something creative for the masses': 'something created for the masses', 'The ultimate study, buddy.': 'The ultimate study buddy.', 'and it is relevant whether the creator': 'and it is irrelevant whether the creator', "We're just staring out a window.": 'Or just staring out a window.', 'a user-mistaking': 'a user mistaking', 'or the unilaterally update': 'or they unilaterally update', 'fear in that': 'fear is that', 'the science study': 'the Science study'}
rules = {k.encode(): v.encode() for k,v in rules.items()}
pattern = re.compile(rb'(?<!\w)(?:' + b'|'.join(re.escape(k) for k in sorted(rules,key=len,reverse=True)) + rb')(?!\w)')
prepared = []
for ext in ('txt','vtt'):
    path = Path('When_Everything_Is_Made_for_You'+'.'+ext)
    old = path.read_bytes()
    new, n = pattern.subn(lambda m: rules[m.group()], old)
    assert re.findall(rb'\r\n|\r|\n',old)==re.findall(rb'\r\n|\r|\n',new)
    assert [l for l in old.splitlines() if b' --> ' in l]==[l for l in new.splitlines() if b' --> ' in l]
    prepared.append((path,old,new,n))
for path,old,new,n in prepared:
    if n:
        backup = path.with_name(path.name+'.bak')
        if not backup.exists():
            backup.write_bytes(old)
        path.write_bytes(new)
    print(f'{path}: {n} replacements')
PYCODE

