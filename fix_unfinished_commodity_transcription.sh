#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
stem = 'How_Flat-Pack_Furniture_Offloads_Unpaid_Labor'
fixes = {
    'domestic harnemy': 'domestic harmony',
    'word list diagrams': 'wordless diagrams',
    'economic leisure of the transaction': 'economic ledger of the transaction',
    'Gilles Lundgren': 'Gillis Lundgren',
    'called the Lovette': 'called the LÖVET',
    'Nathan Jurgensen': 'Nathan Jurgenson',
    'what does a saw mean?': 'what does this all mean?',
    'assembly plan.': 'assembly plant.',
    'Yale failure.': 'E[L_failure].',
    "history and economics regarding": "history in economics regarding",
    "Anne Oakley's": "Ann Oakley's",
    'are national productivity indicators': 'our national productivity indicators',
    'Frederick Hayek': 'Friedrich Hayek',
    'staring confusably': 'staring confusedly',
    'Flatpak economics': 'Flat-pack economics',
    'bedroom-ward rope': 'bedroom wardrobe',
    'pokuyoki': 'poka-yoke',
    'transit-glantic cargo ship': 'transatlantic cargo ship',
    'efficiency game for society': 'efficiency gain for society',
    'Norton, Mojan, and Ariely': 'Norton, Mochon, and Ariely',
    'the GDP logs of sale': 'the GDP logs a sale',
}
prepared = []
for ext in ('.txt', '.vtt'):
    p = Path(stem + ext)
    original = p.read_bytes()
    data = original
    count = 0
    for old, new in fixes.items():
        a, b = old.encode(), new.encode()
        n = data.count(a)
        if n:
            print(f'{p.name}: {n} x {old} -> {new}')
            data = data.replace(a, b)
            count += n
    assert re.findall(rb'\r\n|\r|\n', original) == re.findall(rb'\r\n|\r|\n', data)
    assert [l for l in original.splitlines() if b' --> ' in l] == [l for l in data.splitlines() if b' --> ' in l]
    prepared.append((p, original, data, count))
for p, original, data, count in prepared:
    if data != original:
        backup = p.with_suffix(p.suffix + '.bak')
        if not backup.exists():
            backup.write_bytes(original)
        p.write_bytes(data)
    print(f'{p.name}: {count} replacements')
PY
