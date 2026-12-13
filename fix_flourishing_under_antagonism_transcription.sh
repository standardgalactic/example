#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
rules = {
'Flientian':'Flyxion', 'Frixion':'Flyxion',
'Gene Laeve':'Jean Lave', 'Laeve and Wenger':'Lave and Wenger',
'Matt Bean\'s':"Matt Beane's", 'Bean studies':'Beane studies',
'Duffy, Ganster, and Pagan':'Duffy, Ganster, and Pagon',
'Irving':'Erving', 'Dana Boyd':'danah boyd',
'Hombart, Schor, Schreyer':'Hombert, Schoar, Sraer',
'Or pop and champagne.':"They're popping champagne.",
'math of loss capability':'math of lost capability',
'digital either':'digital ether',
'your constructed time':'your constructive time',
'Society of management often misdiagnosed':'Society and management often misdiagnose',
'if you usable wealth':'if your usable wealth',
'The choices stay and':'The choice to stay and',
}
# Apply only to spoken text, preserving all original line endings.
# Phrase rules spanning lines are avoided to accommodate subtitle cue boundaries.
patterns={k.encode():v.encode() for k,v in rules.items()}
rx=re.compile(rb'(?<![\w])(?:'+b'|'.join(re.escape(k) for k in sorted(patterns,key=len,reverse=True))+rb')(?![\w])')
files=[Path('Why_Vulnerability_at_Work_Is_a_Trap'+ext) for ext in ('.txt','.vtt')]
prepared=[]
for p in files:
    old=p.read_bytes(); new,n=rx.subn(lambda m:patterns[m.group()],old)
    assert re.findall(rb'\r\n|\r|\n',old)==re.findall(rb'\r\n|\r|\n',new)
    assert [l for l in old.splitlines() if b'-->' in l]==[l for l in new.splitlines() if b'-->' in l]
    prepared.append((p,old,new,n))
for p,old,new,n in prepared:
    if n:
        backup=Path(str(p)+'.bak')
        if not backup.exists(): backup.write_bytes(old)
        p.write_bytes(new)
    print(f'{p}: {n} replacements')
PY

