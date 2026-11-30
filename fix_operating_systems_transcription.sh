#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 - "$@" <<'PY'
from pathlib import Path
import sys, shutil, re
base = Path(sys.argv[1]) if len(sys.argv)>1 else Path('.')
stem = 'The_Mathematical_Contracts_of_Operating_Systems'
fixes = {
 'a flag scene calls vacuity': 'Flyxion calls vacuity',
 'Flokian': 'Flyxion', 'Flightix': 'Flyxion', 'Flagstorn': 'Flyxion',
 'Fly axion': 'Flyxion', 'FlyHackson': 'Flyxion',
 'Just proof.': 'Just poof.',
 'Flyxion Exploses in the clipboard': 'Flyxion exposes in the clipboard',
 'Flyxion improves mathematically': 'Flyxion proves mathematically',
 'the sun turns out': 'the sun burns out',
 'represent that A.': 'represent that é.',
 'a single A character': 'a single é character',
 'silicone chips': 'silicon chips',
 'read back the clock': 'turn back the clock',
 'finished the test successfully': 'finished the task successfully',
 'thrown away the print shop': 'thrown away the print job',
 'a constant game of checking': 'a constant game of chicken',
 'non-communative': 'non-commutative',
 'where the image on your monitor': 'or the image on your monitor',
 'round robin.': 'round-robin.',
 'two generals problem': 'Two Generals Problem',
}
paths = [base / (stem + ext) for ext in ('.txt','.vtt')]
results = []
for p in paths:
    raw = p.read_bytes()
    source = raw.decode('utf-8')
    lines = source.splitlines(keepends=True)
    count = 0
    for i,line in enumerate(lines):
        if '-->' in line or line.strip().lstrip('\ufeff') == 'WEBVTT': continue
        for old,new in fixes.items():
            count += line.count(old)
            line = line.replace(old,new)
        lines[i] = line
    updated = ''.join(lines)
    assert re.findall(r'\r\n|\r|\n',source) == re.findall(r'\r\n|\r|\n',updated)
    assert [l for l in source.splitlines() if '-->' in l] == [l for l in updated.splitlines() if '-->' in l]
    results.append((p,raw,updated.encode('utf-8'),count))
for p,raw,updated,count in results:
    if raw != updated:
        backup = p.with_name(p.name+'.bak')
        if not backup.exists(): shutil.copy2(p,backup)
        p.write_bytes(updated)
    print(f'{p.name}: {count} corrections')
PY

