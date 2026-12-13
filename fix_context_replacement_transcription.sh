#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
fixes = {
    'Fleshen': 'Flyxion',
    'Fraction details': 'Flyxion details',
    'Fritchin': 'Flyxion',
    'Irving Goffman': 'Erving Goffman',
    'Marilyn Strathairn': 'Marilyn Strathern',
    'masked viewing': 'massed viewing',
    'masked versus distributed viewing': 'massed versus distributed viewing',
    'maintenance of irrelevant context': 'maintenance of a relevant context',
    'dense philosophical tests': 'dense philosophical texts',
    'unannounced cognitive brick': 'unannounced cognitive break',
    'changing attire.': 'changing a tire.',
    'force in the juggle': 'are forced to juggle',
    'You just lost.': "You're just lost.",
    'one more episode.': 'One Moore Episode.',
    'Human All Too Human': 'Human, All Too Human',
    'on the genealogy of morality': 'On the Genealogy of Morality',
    'from amusing ourselves to death': 'from Amusing Ourselves to Death',
    'Early in listening experiment': 'Early in the listening experiment',
    'watched the game': 'watched The Game',
    'context of the game.': 'context of The Game.',
}
rules = {k.encode(): v.encode() for k,v in fixes.items()}
pattern = re.compile(b'|'.join(re.escape(k) for k in sorted(rules,key=len,reverse=True)))
prepared=[]
for ext in ('txt','vtt'):
    p=Path('How_Digital_Feeds_Dismantle_Your_Memory.'+ext)
    old=p.read_bytes()
    new,n=pattern.subn(lambda m: rules[m.group()],old)
    assert re.findall(rb'\r\n|\r|\n',old)==re.findall(rb'\r\n|\r|\n',new)
    assert [l for l in old.splitlines() if b' --> ' in l]==[l for l in new.splitlines() if b' --> ' in l]
    prepared.append((p,old,new,n))
for p,old,new,n in prepared:
    if n:
        backup=p.with_name(p.name+'.bak')
        if not backup.exists(): backup.write_bytes(old)
        p.write_bytes(new)
    print(f'{p}: {n} replacements')
PY

