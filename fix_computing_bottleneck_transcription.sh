#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 - <<'PY'
from pathlib import Path
import shutil,re
stem='The_Real_Bottleneck_in_Modern_Computing'
fixes={
'complex cords':'complex chords',
'absolute tragedy of swipe':'absolute tragedy of Swype',
'Oh, swipe.':'Oh, Swype.',
'paper brings up swipe':'paper brings up Swype',
'Swipe was such':'Swype was such',
'Swipe died':'Swype died',
'swipe keyboard':'Swype keyboard',
'pin gestures':'pen gestures',
'spitting up a new container':'spinning up a new container',
'Rodiger and Karpika':'Roediger and Karpicke',
"Flyxion coin's":"Flyxion coins",
'It is in an investment portfolio':'It is an investment portfolio',
'Set-E-U-O forward slash pipe fail.':'set -euo pipefail.',
'emergency break':'emergency brake',
'ImageMagic ':'ImageMagick ',
'AutoHotKey':'AutoHotkey',
'auto-hot key':'AutoHotkey',
'Win Active':'WinActive',
'a practice programmer':'a practiced programmer',
'formal logic and conversational syntax':'formal logic in conversational syntax',
'Sirius Bash scripts':'serious Bash scripts',
'first draft to the code':'first draft of the code',
'Matthias Felison':'Matthias Felleisen',
'Felison makes':'Felleisen makes',
'AGDA or COC':'Agda or Coq',
'groomed reality':'grim reality',
'RSA 250':'RSA-250',
'6 tillions':'sextillions',
}
updates=[]
for ext in ('.txt','.vtt'):
 p=Path(stem+ext); raw=p.read_bytes(); s=raw.decode('utf-8'); lines=s.splitlines(keepends=True); n=0
 for i,line in enumerate(lines):
  if '-->' in line or line.strip().lstrip('\ufeff')=='WEBVTT': continue
  for a,b in fixes.items():
   n+=line.count(a); line=line.replace(a,b)
  lines[i]=line
 t=''.join(lines)
 assert re.findall(r'\r\n|\r|\n',s)==re.findall(r'\r\n|\r|\n',t)
 assert [l for l in s.splitlines() if '-->' in l]==[l for l in t.splitlines() if '-->' in l]
 updates.append((p,raw,t.encode('utf-8'),n))
for p,raw,t,n in updates:
 if raw!=t:
  bak=Path(str(p)+'.bak')
  if not bak.exists(): shutil.copy2(p,bak)
  p.write_bytes(t)
 print(f'{p.name}: {n} corrections')
PY

