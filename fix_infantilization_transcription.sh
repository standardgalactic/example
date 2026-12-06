#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import shutil,re
fixes={
'Inventilization':'Infantilization',
'Non-Acquisient Competence':'Non-Acquisition Competence',
'It weeds together':'It weaves together',
'immediately do comparisons':'immediately drew comparisons',
'This improduces':'This introduces',
'in-shittification':'enshittification',
'beat and switch':'bait and switch',
'You do exactly what it will execute':'You know exactly what it will execute',
'Muse term':'Muse Charm',
'ELISA':'ELIZA',
'NASA and Moon':'Nass and Moon',
'Hole and Aguirre':'Hoel and Aguirre',
'repair forms':'repair forums',
'clauses varied on':'clauses buried on',
'friction of our lines':'friction of our lives',
' labor saved its immense':' labor saved is immense',
'AI\'s waiting threshold':'AI\'s weighting threshold',
'advisor strength':'advise restraint',
'Metamuse charm':'Meta Muse Charm',
'Shimizu, Tonkam, and Fan':'Shimizu, HtaungKham, and Fan',
'dope mean hit':'dopamine hit',
'shatter the solution':'shatter this illusion',
'Bloxium':'Flyxion',
'you should be forced to walk':'you shouldn\'t be forced to walk',
'procedural ascent':'procedural assent',
' the Flyxion\'s paper':' Flyxion\'s paper',
'Muse charm':'Muse Charm',
}
updates=[]
for ext in ('.txt','.vtt'):
 p=Path('Why_Powerful_Machines_Hide_Behind_Cartoons'+ext); raw=p.read_bytes(); s=raw.decode('utf-8'); lines=s.splitlines(keepends=True); counts={}
 for i,line in enumerate(lines):
  if '-->' in line or line.strip().lstrip('\ufeff')=='WEBVTT': continue
  for old,new in fixes.items():
   n=line.count(old)
   if n: counts[old]=counts.get(old,0)+n; line=line.replace(old,new)
  lines[i]=line
 out=''.join(lines)
 assert re.findall(r'\r\n|\r|\n',s)==re.findall(r'\r\n|\r|\n',out)
 assert [l for l in s.splitlines() if '-->' in l]==[l for l in out.splitlines() if '-->' in l]
 updates.append((p,raw,out.encode('utf-8'),counts))
for p,raw,out,counts in updates:
 if raw!=out:
  backup=p.with_name(p.name+'.bak')
  if not backup.exists(): shutil.copy2(p,backup)
  p.write_bytes(out)
 print(f'{p.name}: {sum(counts.values())} corrections')
PY

