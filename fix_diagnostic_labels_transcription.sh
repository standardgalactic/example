#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 - <<'PY'
from pathlib import Path
import re, shutil
fixes = {
'80% for my parents':'80% from my parents',
'additive genetic variants':'additive genetic variance',
'manual of the DSM':'manual, or the DSM',
'brilliant Falwell question':'brilliant follow-up question',
'start quarterback':'star quarterback',
'kneading heads both times':'needing heads both times',
'and-be conjunctive rule':'AND conjunctive rule',
'Prader philosophical point':'broader philosophical point',
'the variants in the specific environments':'the variance in the specific environments',
'discovery and deduction':'discovery and induction',
'dynamic systems':'dynamical systems',
'a course behavioral checklist':'a coarse behavioral checklist',
'a course description':'a coarse description',
'nothing more than reflection':'nothing more than a reflection',
}
updates=[]
for ext in ('.txt','.vtt'):
    p=Path('The_Math_Behind_Diagnostic_Labels'+ext)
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

