#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 - <<'PY'
from pathlib import Path
import re, shutil
fixes = {
'Plossian':'Flyxion','Flictian':'Flyxion',"Pagovian's":"Flyxion's",'Pagovian':'Pigouvian','Pagoo.':'Pigou.', 'engineered marina':'engineered merino','Arcteryx':"Arc'teryx",'expect its consumers':'expect as consumers','You did.':'He did.','typing a Python code':'typing Python code','waiting for its supervisor':'waiting for their supervisor','at the first line':'at the first sign','exposing the lure':'exposing the lower','in a small electrical':'And a small electrical','Devolving a':'Developing a','progress and consumption':'progress in consumption','structurally born by':'structurally borne by','They rely on freezing on':'They rely on freezing,','sanitary portable toilets if':'unsanitary portable toilets if','nowhere to watch':'nowhere to wash'}
# Match whole words to avoid changing unsanitary on subsequent runs.
updates=[]
for ext in ('.txt','.vtt'):
    p=Path('Who_Pays_for_Your_Indoor_Comfort'+ext)
    raw=p.read_bytes(); source=raw.decode('utf-8'); lines=source.splitlines(keepends=True); count=0
    for i,line in enumerate(lines):
        if '-->' in line or line.strip().lstrip('\ufeff')=='WEBVTT': continue
        for old,new in fixes.items():
            line,n=re.subn(r'(?<!\w)'+re.escape(old),lambda m:new,line); count+=n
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
