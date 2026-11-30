#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 - <<'PY'
from pathlib import Path
import re, shutil
stem='Environmental_Side_Channels_and_the_Expiration_of_Privacy'
fixes={
'cultures video': "Colsto's video",
'Colstow':'Colsto',
'formula of Flyxion details':'formula that Flyxion details',
'flags and notes':'Flyxion notes',
'lateral measurements':'later measurements',
'Flyeran':'Flyxion',
'Flaikertsen':'Flyxion',
'Flaikert breaks':'Flyxion breaks',
'Bizok and Chia':'Biczók and Chia',
'Flying On':'Flyxion',
'Sal Gannick':'Salganik',
'algorithm flies you':'algorithm flags you',
'Floxham':'Flyxion',
"institution can't extract a fact":"institution can extract a fact",
'source file where the inferred results':'source file or the inferred results',
'Fliegerson':'Flyxion',
'Under related results':'Unrelated results',
'Lurian magnification':'Eulerian magnification',
'becoming censors for each other':'becoming sensors for each other',
'geotag video':'geotagged video',
'blade pass frequency':'blade-pass frequency',
'out of hat':'out of a hat',
}
updates=[]
for ext in ('.txt','.vtt'):
    p=Path(stem+ext); raw=p.read_bytes(); src=raw.decode('utf-8'); lines=src.splitlines(keepends=True); count=0
    for i,line in enumerate(lines):
        if '-->' in line or line.strip().lstrip('\ufeff')=='WEBVTT': continue
        for old,new in fixes.items():
            count+=line.count(old); line=line.replace(old,new)
        lines[i]=line
    result=''.join(lines)
    assert re.findall(r'\r\n|\r|\n',src)==re.findall(r'\r\n|\r|\n',result)
    assert [l for l in src.splitlines() if '-->' in l]==[l for l in result.splitlines() if '-->' in l]
    updates.append((p,raw,result.encode('utf-8'),count))
for p,raw,result,count in updates:
    if raw!=result:
        backup=p.with_name(p.name+'.bak')
        if not backup.exists(): shutil.copy2(p,backup)
        p.write_bytes(result)
    print(f'{p.name}: {count} corrections')
PY

