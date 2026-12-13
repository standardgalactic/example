#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
rules = {
 're-drive the logical conclusion': 're-derive the logical conclusion',
 'lose their attention': 'lose their tension',
 'architecture of the sport': 'architecture of the store',
 'subtly prove': 'suddenly prove',
 'locality repair in action': 'locality of repair in action',
 'concept of fluence': 'concept of fluents',
 'Fluence.': 'Fluents.',
 'historical diversion': 'historical divergence',
 'concludes, while 100,000': 'concludes, wow, 100,000',
 'justification story': 'justification store',
 'phylloxian': 'Flyxion',
 'logit graph': 'logic graph',
 'simply issue a command': 'simply issues a command',
 'set of quarantine documents': 'set of quarantined documents',
 'into the hood.': 'under the hood.',
 'Lexium proposes': 'Flyxion proposes',
 'and have been re-verified': "and haven't been re-verified",
 'the charted': 'the sharded',
 'card in RTX 5060': 'card, an RTX 5060',
 'with held forms': 'withheld forms',
 'these the word': 'they use the word',
 'On the unguided': 'On the CPU-guided',
 'trading diet': 'training diet',
 'Flyxion\nSolution': "Flyxion's\nsolution",
 'If likes on or a lab like': 'If Flyxion or a lab like',
 'biology or silicone': 'biology or silicon',
}
# Leave acoustically ambiguous wording alone; never alter experimental claims.
for k in ['On the unguided', 'concludes, while 100,000', 'Flyxion\nSolution', 'and have been re-verified']:
    rules.pop(k)
lookup = {k.encode():v.encode() for k,v in rules.items()}
pattern = re.compile(b'|'.join(re.escape(k) for k in sorted(lookup,key=len,reverse=True)))
changes=[]
for ext in ('txt','vtt'):
    p=Path('Teaching_Models_to_Retrace_Their_Steps.'+ext)
    old=p.read_bytes()
    new,n=pattern.subn(lambda m:lookup[m.group()],old)
    assert re.findall(rb'\r\n|\r|\n',old)==re.findall(rb'\r\n|\r|\n',new)
    assert [l for l in old.splitlines() if b' --> ' in l]==[l for l in new.splitlines() if b' --> ' in l]
    changes.append((p,old,new,n))
for p,old,new,n in changes:
    if n:
        backup=p.with_name(p.name+'.bak')
        if not backup.exists(): backup.write_bytes(old)
        p.write_bytes(new)
    print(f'{p}: {n} replacements')
PY

