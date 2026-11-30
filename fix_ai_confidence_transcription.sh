#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 - <<'PY'
from pathlib import Path
import re, shutil
stem = 'Why_AI_Confidence_Is_Not_Certification'
fixes = {'Flogsian':'Flyxion','Vloxon':'Flyxion','Philoxium':'Flyxion','Flyantium':'Flyxion','Breyer score':'Brier score','discovered a fairarchy':'discovered a hierarchy','world-world scenario':'real-world scenario','patient crib':'patient group','is performed arithmetic':'has performed arithmetic','drinks and similar glasses':'drinks in similar glasses','for a scalarizing':'for scalarizing','computational vision app':'computer vision app','common mode error':'common-mode error'}
updates=[]
for ext in ('.txt','.vtt'):
    p=Path(stem+ext); raw=p.read_bytes(); source=raw.decode('utf-8'); lines=source.splitlines(keepends=True); count=0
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
