#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 - <<'PY'
from pathlib import Path
import re, shutil
stem='Why_Intelligence_Sabotages_Real_Learning'
fixes={'Earl Wenger':'Erlwanger','Jonnyi':'Gyöngyi','Garcia Molina':'Garcia-Molina','Wilhelm von Austin':'Wilhelm von Osten','Oskar Funks':'Oskar Pfungst','Pneumonics practice encoding':'Mnemonics practice encoding','Meming intentionally':'Meaning intentionally','detected irregularity':'detected a regularity','add 15 and 25':'add 1/5 and 2/5','200 SATAs':'200 status','FIBO seekers':'fiber seekers','struggling and frustration':'struggling in frustration'}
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

