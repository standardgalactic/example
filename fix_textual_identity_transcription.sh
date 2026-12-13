#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PYFIX'
from pathlib import Path
import re
rules = {'FlySong': 'Flyxion', 'Fluoroxian': 'Flyxion', 'Fleisian': 'Flyxion', 'Flaxman': 'Flyxion', 'Jacquard': 'Jaccard', 'Eloy': 'Eloi', 'auto map specification': 'AutoMap specification', 'Fultinek': 'Foltýnek', 'algorithms like Broders,': 'algorithms like Broder’s,', 'is in proof of copying': 'isn’t proof of copying', 'successively separates': 'successfully separates', 'drives us home': 'drives this home', 'your service catch fire': 'your servers catch fire', 'paper is so disrupted': 'paper is so disruptive', 'when you were looking': 'when you are looking', 'We can call it AN,': 'We can call it A_n,', 'this 2N mathematical model': 'this 2n mathematical model', 'latex calibration cases': 'LaTeX calibration cases'}
pattern = re.compile(b'|'.join(re.escape(k.encode()) for k in sorted(rules,key=len,reverse=True)))
lookup = {k.encode():v.encode() for k,v in rules.items()}
prepared = []
for ext in ('.txt','.vtt'):
    p = Path('When_Tiny_Watermarks_Break_Plagiarism_Scores' + ext)
    old = p.read_bytes()
    new, count = pattern.subn(lambda m: lookup[m.group()],old)
    assert re.findall(rb'\r\n|\r|\n',old)==re.findall(rb'\r\n|\r|\n',new)
    assert [l for l in old.splitlines() if b' --> ' in l]==[l for l in new.splitlines() if b' --> ' in l]
    prepared.append((p,old,new,count))
for p,old,new,count in prepared:
    if count:
        backup = p.with_name(p.name+'.bak')
        if not backup.exists():
            backup.write_bytes(old)
        p.write_bytes(new)
    print(f'{p}: {count} replacements')
PYFIX

