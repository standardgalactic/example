#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 - <<'PY'
from pathlib import Path
import shutil
stem = 'How_AI_Dissolves_Industrial_Boundaries'
fixes = {
 'autofact': 'Autofac',
 'Autofact': 'Autofac',
 'hyper edge': 'hyperedge',
 'They wanted the massive lighting energy bill.': 'They wanted to reduce the massive lighting energy bill.',
 'the pipes were burst': 'the pipes would burst',
 '10,000-in-first factory': '10,001st factory',
 'The pool data': 'The pooled data',
 'is often perspective.': 'is often prospective.',
 'super linearly': 'superlinearly',
 'sitting still on the face of': 'sitting still in the face of',
 'No, it seems harmless enough.': 'Now, it seems harmless enough.',
 'standard oil buying': 'Standard Oil buying',
}
updates = []
for ext in ('.txt', '.vtt'):
    p = Path(stem + ext)
    raw = p.read_bytes()
    original = raw.decode('utf-8')
    lines = original.splitlines(keepends=True)
    count = 0
    for i, line in enumerate(lines):
        if '-->' in line or line.strip() == 'WEBVTT': continue
        for old, new in fixes.items():
            count += line.count(old)
            line = line.replace(old, new)
        lines[i] = line
    updated = ''.join(lines)
    assert len(updated.splitlines()) == len(original.splitlines())
    assert [l for l in updated.splitlines() if '-->' in l] == [l for l in original.splitlines() if '-->' in l]
    updates.append((p, raw, updated.encode('utf-8'), count))
for p, raw, updated, count in updates:
    if raw != updated:
        backup = p.with_name(p.name + '.bak')
        if not backup.exists(): shutil.copy2(p, backup)
        p.write_bytes(updated)
    print(f'{p.name}: {count} corrections')
PY

