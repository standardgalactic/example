#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 - <<'PY'
from pathlib import Path
import re, shutil
stem = 'The_Flawed_Science_of_Bullshit_Detection'
fixes = {
 'acoherent.': 'coherent.',
 'Flaggen-Riley notes': 'Flyxion wryly notes',
 'phylaction': 'Flyxion',
 'Flight scene introduces': 'Flyxion introduces',
 'Felixium': 'Flyxion',
 'Forclosure': 'Foreclosure',
 'Peter Aberdathy': 'Peter Abernathy',
 'Piper Heron': 'Piper Harron',
 "Heron's": "Harron's",
 'Hair improved, they are not the same thing.': 'Harron proved they are not the same thing.',
 "they're deep comprehension": 'their deep comprehension',
 'correlation of a different score': 'correlation of a difference score',
 'Penny Cook': 'Pennycook',
 'seven ghosts experiments': 'seven ghost experiments',
 'AI slot': 'AI slop',
 'Flyxion sites': 'Flyxion cites',
 'super glued': 'superglued',
 'profound sounding': 'profound-sounding',
 'impressive sounding': 'impressive-sounding',
}
updates=[]
for ext in ('.txt','.vtt'):
    p=Path(stem+ext)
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

