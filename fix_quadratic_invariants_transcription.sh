#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
fixes = {
 'Quadratic Invariance and Relational Distance': 'Quadratic Invariants and Relational Distance',
 'Sokotoa': 'SOH-CAH-TOA',
 'Sign is opposite': 'Sine is opposite',
 'kept for me in algebra class': 'kept from me in algebra class',
 'cutting the street through': 'cutting straight through',
 'Just the first art': 'Just the first part',
 'an ebullient hypercube': 'in a Boolean hypercube',
 'Jacquard': 'Jaccard',
 'Jakar': 'Jaccard',
 'minhash': 'MinHash',
 'Minhash': 'MinHash',
 'Min hash': 'MinHash',
 'locked a dead center': 'locked at dead center',
 'speed of light, see,': 'speed of light, c,',
 'Lawrence factor': 'Lorentz factor',
 'Herman Minkowski': 'Hermann Minkowski',
 'hyperboiloid': 'hyperboloid',
 'Lorentz booths': 'Lorentz boosts',
 'counting of hemming': 'counting of Hamming',
 'using hamming distance': 'using Hamming distance',
}
prepared = []
for ext in ('txt', 'vtt'):
    p = Path('How_Pythagoras_Links_Algorithms_to_Spacetime.' + ext)
    raw = p.read_bytes()
    new = raw
    count = 0
    for old, replacement in fixes.items():
        old, replacement = old.encode(), replacement.encode()
        count += new.count(old)
        new = new.replace(old, replacement)
    assert re.findall(rb'\r\n|\r|\n', raw) == re.findall(rb'\r\n|\r|\n', new)
    assert [x for x in raw.splitlines() if b'-->' in x] == [x for x in new.splitlines() if b'-->' in x]
    prepared.append((p, raw, new, count))
for p, raw, new, count in prepared:
    if raw != new:
        backup = p.with_name(p.name + '.bak')
        if not backup.exists():
            backup.write_bytes(raw)
        p.write_bytes(new)
    print(f'{p}: {count} replacements')
PY
