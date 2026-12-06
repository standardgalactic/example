#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 - <<'PY'
from pathlib import Path
import re, shutil
stem = 'Why_Physics_Protects_Modern_Encryption'
fixes = {
    "Flexer's paper": "Flyxion's paper",
    'the core thesis of laxium pushes here': 'the core thesis that Flyxion pushes here',
    'Fixion vehemently': 'Flyxion vehemently',
    'The synthesis flies and demands': 'The synthesis Flyxion demands',
    'intentional representation': 'intensional representation',
    'an intentional\n': 'an intensional\n',
    'a new algorithm is broken encryption': 'a new algorithm has broken encryption',
    'nearest Crean value': 'nearest clean value',
    'smartphone into your pocket': 'smartphone in your pocket',
    "Doesn't disk compression": "Doesn't this compression",
    'with a hype around': 'with the hype around',
    'two n complex amplitudes': 'two to the n complex amplitudes',
    'Search LWE': 'Search-LWE',
    'Decision LWE': 'Decision-LWE',
    'ring LWE': 'Ring-LWE',
}
updates=[]
for ext in ('.txt','.vtt'):
    p=Path(stem+ext); raw=p.read_bytes(); source=raw.decode('utf-8'); count=0; lines=[]
    for line in source.splitlines(keepends=True):
        if '-->' not in line:
            for old,new in fixes.items():
                count+=line.count(old); line=line.replace(old,new)
            if line.rstrip('\r\n').endswith('an intentional'):
                line=line.replace('an intentional','an intensional'); count+=1
        lines.append(line)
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

