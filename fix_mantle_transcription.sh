#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
rules = {
 'bummed shoulder':'bumped shoulder',
 'as a heavy dose of human assumption':'adds a heavy dose of human assumption',
 'Or we\'re talking Christian':"We're talking Christian",
 "Let's untack this.":"Let's unpack this.",
 'toothworm incantation':'tooth-worm incantation',
 'streptococcus mutans':'Streptococcus mutans',
 'out-raddles':'out rattles',
 'entirely clear to the accusation':'entirely cleared of the accusation',
 'returns him his duties':'returns from his duties',
 'secures a temporary piece':'secures a temporary peace',
 "Elisha's disappearance":"Elijah's disappearance",
 'just picked Elisha up':'just picked Elijah up',
 'Stugatsky brothers':'Strugatsky brothers',
 'close to a scalp':'close to his scalp',
 'the script has established as a young daughter':'the script has established has a young daughter',
 'Naeem':'Naim',
 'points his discrepancy out':'points this discrepancy out',
 'Saul severed him':"Saul's severed hem",
 'Bacillides':'Basilides',
 'simple toothic':'simple toothache',
 'It really waits for the people':'It really weighs on the people',
}
# Leave ambiguous closing wording unchanged without audio.
rules.pop('It really waits for the people')
pattern = re.compile(b'|'.join(re.escape(k.encode()) for k in sorted(rules,key=len,reverse=True)))
lookup = {k.encode():v.encode() for k,v in rules.items()}
base = 'How_Partial_Evidence_Becomes_Historical_Certainty'
prepared = []
for ext in ('txt','vtt'):
    p = Path(base+'.'+ext)
    old = p.read_bytes()
    new,n = pattern.subn(lambda m: lookup[m.group()],old)
    assert re.findall(rb'\r\n|\r|\n',old)==re.findall(rb'\r\n|\r|\n',new)
    assert [l for l in old.splitlines() if b' --> ' in l]==[l for l in new.splitlines() if b' --> ' in l]
    prepared.append((p,old,new,n))
for p,old,new,n in prepared:
    if n:
        backup = p.with_name(p.name+'.bak')
        if not backup.exists(): backup.write_bytes(old)
        p.write_bytes(new)
    print(f'{p}: {n} replacements')
PY

