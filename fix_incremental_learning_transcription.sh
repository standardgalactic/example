#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 - <<'PY'
from pathlib import Path
import re, shutil
fixes = {
    'a principal Flyxion called': 'a principle Flyxion calls',
    "Lexian's system": "Flyxion's system",
    'via trace dependencies': 'via traced dependencies',
    'no one was heard': 'no one was hurt',
    'called Stars.': 'called Stars!',
    'S.T.A.R.S.': 'Stars!',
    'OCI score': 'Ochiai score',
    'Proposition 3D 9.1': 'Proposition 39.1',
    'mathematical poof': 'mathematical proof',
    'chat bot': 'chatbot',
    'strictly append only': 'strictly append-only',
}
updates = []
for ext in ('.txt', '.vtt'):
    p = Path('Beyond_Static_Models_with_Incremental_Learning' + ext)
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
PY

