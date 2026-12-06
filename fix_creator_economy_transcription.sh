#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 - <<'PY'
from pathlib import Path
import re, shutil
stem='Why_the_Creator_Economy_Is_Mathematically_Impossible'
fixes={
'paper actually fights a career feature':'paper actually cites a career feature',
'Well, the future was prompted':'Well, the feature was prompted',
'mass of superstars':'massive superstars',
'I see the track':'I see the trap',
'Fleikhoff':'Flyxion',
'Brooke Aaron Duffy':'Brooke Erin Duffy',
'a sub-stack':'a Substack',
'corporation reaves':'corporation reaps',
"What's a perfect framing?":"That's a perfect framing.",
'TULAC contest':'Tullock contest',
'Tulloch model':'Tullock model',
'total pi of audience':'total pie of audience',
'alter pick':'alter pitch',
'tactic knowledge':'tacit knowledge',
'floof dynamics':'fluid dynamics',
"Flex and Neri, it's":"Flyxion narrates",
'hidden tacks of visibility':'hidden tax of visibility',
'PR form':'PR firm',
'Ulrich Brockling':'Ulrich Bröckling',
"Robin Hansen's":"Robin Hanson's",
'A-B, testing':'A/B testing',
'while your exhaustion':'well, your exhaustion',
'fee as FI':'fee as phi',
'FI is at least':'phi is at least',
'FI fee':'phi fee',
'FI times B':'phi times B',
}
updates=[]
for ext in ('.txt','.vtt'):
 p=Path(stem+ext); raw=p.read_bytes(); s=raw.decode('utf-8'); lines=s.splitlines(keepends=True); count=0
 for i,line in enumerate(lines):
  if '-->' in line or line.strip().lstrip('\ufeff')=='WEBVTT': continue
  for old,new in fixes.items():
   n=line.count(old)
   if n: print(f'{ext}: {old} -> {new} ({n})'); count+=n; line=line.replace(old,new)
  lines[i]=line
 out=''.join(lines)
 assert re.findall(r'\r\n|\r|\n',s)==re.findall(r'\r\n|\r|\n',out)
 assert [l for l in s.splitlines() if '-->' in l]==[l for l in out.splitlines() if '-->' in l]
 updates.append((p,raw,out.encode('utf-8'),count))
for p,raw,out,count in updates:
 if raw!=out:
  backup=p.with_name(p.name+'.bak')
  if not backup.exists(): shutil.copy2(p,backup)
  p.write_bytes(out)
 print(f'{p.name}: {count} corrections')
PY

