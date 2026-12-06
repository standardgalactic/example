#!/usr/bin/env bash
set -euo pipefail
cd "${1:-$(dirname "${BASH_SOURCE[0]}")}"
python3 - <<'PYFIX'
from pathlib import Path
import re
fixes = {'stunning tease of intellectual architecture': 'stunning piece of intellectual architecture', 'physical position to store': 'physical precision to store', 'single-edition step': 'single addition step', 'across a silicon': 'across the silicon', 'memrister': 'memristor', 'tritts': 'trits', 'tritt': 'trit', "Friesian-Kanon's": "Frieze and Kannan's", 'Fries-Kanon': 'Frieze–Kannan', 'LLVM, IR': 'LLVM IR', 'RoofLine': 'Roofline', 'strikes the random': 'strikes the RAM', 'Representation is Not Execution': 'Representation Is Not Execution', 'It does not mean to be fast': 'It does not need to be fast'}
for ext in ('txt','vtt'):
    p = Path('The_Hidden_Cost_of_Exactness.' + ext)
    raw = p.read_bytes()
    data = raw.decode('utf-8')
    count = 0
    for old, new in fixes.items():
        data, n = re.subn(re.escape(old), lambda m: new, data)
        count += n
    backup = p.with_name(p.name + '.bak')
    if not backup.exists():
        backup.write_bytes(raw)
    if count:
        p.write_bytes(data.encode('utf-8'))
    print(f'{p}: {count} corrections')
PYFIX

