#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 - <<'PY'
from pathlib import Path
import re, shutil
fixes = {
    'scrubble a mathematical equation': 'scribble a mathematical equation',
    'lean-for, formal proof': 'Lean 4 formal proof',
    "doctor's code": "doctor's coat",
    'The code is real.': 'The coat is real.',
    'Psyche Project, CYC': 'Cyc Project, CYC',
    'Psyche Project': 'Cyc Project',
    'researchers behind Psyche': 'researchers behind Cyc',
    'omniscient psych machines': 'omniscient Cyc machines',
    "It's been an astronomical amount of time": 'They spent an astronomical amount of time',
    'Statistics Glass': 'statistics class',
    '32 items and 64 slots': '32 items in 64 slots',
    'domino sugar': 'Domino sugar',
    'cheating this map': 'cheating this math',
    'A hatter': 'A hacker',
    'LIMA 9.2': 'Lemma 9.2',
    'Hamming-Wade experiment': 'Hamming-weight experiment',
    'guess all the company': 'guess all the combinations',
    'anthropic lattice cryptography': 'Anthropic lattice cryptography',
    'latter of six claims': 'ladder of six claims',
    'If Antefic': 'If Anthropic',
    'lien for formalization': 'Lean 4 formalization',
    'lean form mathematical proof': 'Lean 4 mathematical proof',
    'Moby Dick password': 'Moby-Dick password',
    'cryptographic git commit hashes': 'cryptographic Git commit hashes',
}
updates=[]
for ext in ('.txt','.vtt'):
    p=Path('Why_Perfect_Math_Cannot_Break_Encryption'+ext)
    raw=p.read_bytes(); source=raw.decode('utf-8'); lines=source.splitlines(keepends=True); count=0
    for i,line in enumerate(lines):
        if '-->' in line or line.strip().lstrip('\ufeff')=='WEBVTT': continue
        for old,new in fixes.items():
            count+=line.count(old); line=line.replace(old,new)
        lines[i]=line
    result=''.join(lines)
    assert re.findall(r'\r\n|\r|\n',source)==re.findall(r'\r\n|\r|\n',result)
    assert [l for l in source.splitlines() if '-->' in l]==[l for l in result.splitlines() if '-->' in l]
    updates.append((p,raw,result.encode('utf-8'),count))
for p,raw,result,count in updates:
    if raw!=result:
        backup=p.with_name(p.name+'.bak')
        if not backup.exists(): shutil.copy2(p,backup)
        p.write_bytes(result)
    print(f'{p.name}: {count} corrections')
PY

