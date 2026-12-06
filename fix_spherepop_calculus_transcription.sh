#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 - <<'PY'
from pathlib import Path
import re, shutil
stem='Replacing_Parentheses_with_Spherepop_Calculus'
fixes={'Sphere Pop':'Spherepop','Sphere pop':'Spherepop','SpherePOP':'Spherepop','SpherePop':'Spherepop','sphere pop,':'Spherepop,','world of sphere pop':'world of Spherepop','spherapop-like':'Spherepop-like',"It's mouthful.":"It's a mouthful.",'visualize this permanent.':'visualize this permanence.','trace the providence':'trace the provenance','atom of H, E':'Adm of H, E','that either history is primary':'that neither history is primary','Moses Schoenfinkel':'Moses Schönfinkel','never, ever terminated':'never, ever terminates','a type in context':'a typing context','cock or agda':'Coq or Agda','Martin Luther type theory':'Martin-Löf type theory','data providence':'data provenance','does this apply that':'does this imply that',"Schrodinger's cat":"Schrödinger's cat",'or the language checks':'where the language checks'}
updates=[]
for ext in ('.txt','.vtt'):
 p=Path(stem+ext); raw=p.read_bytes(); source=raw.decode('utf-8'); lines=source.splitlines(keepends=True); count=0
 for i,line in enumerate(lines):
  if '-->' in line or line.strip().lstrip('\ufeff')=='WEBVTT': continue
  for old,new in fixes.items():
   if old==new: continue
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

