#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 - <<'PY'
from pathlib import Path
import re, shutil
fixes = {
    "We're in the computer's memory": "Or in the computer's memory",
    'proof assistance and': 'proof assistants and',
    'Bullyproof code': 'Bulletproof code',
    'Flaggett': 'Flyxion',
    'Phlyoxin': 'Flyxion',
    'Thierry Coquin': 'Thierry Coquand',
    'Gérard Houet': 'Gérard Huet',
    'Mazurkovitz': 'Mazurkiewicz',
    'Mazurkovich': 'Mazurkiewicz',
    'Mazurkevich': 'Mazurkiewicz',
    'casually identical': 'causally identical',
    'the providence of both': 'the provenance of both',
    'intentional': 'intensional',
    'Intentional': 'Intensional',
    'Flyxion improved this': 'Flyxion proved this',
    'automate approvers': 'automated provers',
    'directed Eklik graphs': 'directed acyclic graphs',
    'using craft theory': 'using graph theory',
    'Xiaohui Luo': 'Zhaohui Luo',
    'Lego and plastic': 'LEGO and Plastic',
    'SpherePop': 'Spherepop',
    'SpherePOP': 'Spherepop',
    'Sphere Pop': 'Spherepop',
    'sphere pop': 'Spherepop',
    'spherepop': 'Spherepop',
    'dependency dag': 'dependency DAG',
    'meta theory section': 'metatheory section',
}
updates=[]
for ext in ('.txt','.vtt'):
    p=Path('Why_Spherepop_Gives_Math_a_Memory'+ext)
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

