#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 - <<'PYCODE'
from pathlib import Path
import re, shutil
fixes = {'ambition fee': 'admission fee', 'the Nature Conservancy': 'The Nature Conservancy', 'on Brompton': 'unprompted', 'closing public libraries to funding health clinics': 'closing public libraries, defunding health clinics', 'fear-free debated': 'fiercely debated', "Ivan Elitch's": "Ivan Illich's", 'Dwayne Elgin': 'Duane Elgin', 'Georgios Callis': 'Giorgos Kallis', 'phleosis research': "Flyxion's research"}
updates = []
for ext in ('.txt', '.vtt'):
    p = Path('The_Price_of_Getting_Away' + ext)
    raw = p.read_bytes()
    source = raw.decode('utf-8')
    lines = source.splitlines(keepends=True)
    count = 0
    for i, line in enumerate(lines):
        if '-->' in line or line.strip().lstrip('\ufeff') == 'WEBVTT':
            continue
        for old, new in fixes.items():
            count += line.count(old)
            line = line.replace(old, new)
        lines[i] = line
    result = ''.join(lines)
    assert re.findall(r'\r\n|\r|\n', source) == re.findall(r'\r\n|\r|\n', result)
    assert [l for l in source.splitlines() if '-->' in l] == [l for l in result.splitlines() if '-->' in l]
    updates.append((p, raw, result.encode('utf-8'), count))
for p, raw, result, count in updates:
    if raw != result:
        backup = p.with_name(p.name + '.bak')
        if not backup.exists():
            shutil.copy2(p, backup)
        p.write_bytes(result)
    print(f'{p.name}: {count} corrections')
PYCODE

