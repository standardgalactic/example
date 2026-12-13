#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re, shutil
rules = {
    'Lindemeyer': 'Lindenmayer',
    'L systems': 'L-systems',
    '121,393 simple string': '121,393-symbol string',
    'like Zlib': 'like zlib',
    'identity of viewer assigns': 'identity a viewer assigns',
    'score to zero': 'score it zero',
    'found to deride this exact claim': 'found to derive this exact claim',
    'the smart funds': 'the smartphones',
    'like, the sixth sense.': 'like, The Sixth Sense.',
    'Shannon Information Theory': 'Shannon information theory',
}
pattern = re.compile(b'|'.join(re.escape(k.encode()) for k in sorted(rules,key=len,reverse=True)))
lookup = {k.encode():v.encode() for k,v in rules.items()}
prepared=[]
for ext in ('txt','vtt'):
    p=Path('The_Mathematical_Limits_of_Generative_Models.'+ext)
    old=p.read_bytes()
    new,n=pattern.subn(lambda m:lookup[m.group()],old)
    assert re.findall(rb'\r\n|\r|\n',old)==re.findall(rb'\r\n|\r|\n',new)
    assert [l for l in old.splitlines() if b' --> ' in l]==[l for l in new.splitlines() if b' --> ' in l]
    prepared.append((p,old,new,n))
for p,old,new,n in prepared:
    if old!=new:
        backup=Path(str(p)+'.bak')
        if not backup.exists(): shutil.copy2(p,backup)
        p.write_bytes(new)
    print(f'{p.name}: {n} replacements')
PY

