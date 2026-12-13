#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "$0")}"
python3 - <<'PY'
from pathlib import Path
import re
fixes = {
 'Flagstrand':'Flyxion', 'Flaglerone':'Flyxion', 'Afflaction':'Flyxion', 'FlightExon':'Flyxion',
 'Flyxion oil':'flaxseed oil', 'macelle':'micelle', 'single scholar number':'single scalar number',
 'that a pantry isn\'t':'then a pantry isn\'t', 'use it microwave':'use a microwave',
 'chain reaction to place':'chain reaction to take place', 'alkaline solution in heat':'alkaline solution and heat',
 'Colombian exchange':'Columbian Exchange', 'niacinamalization':'nixtamalization',
 'mandating iodine and salt':'mandating iodine in salt', 'Meaning a new surplus':'Meaning any surplus',
 'A new slack':'Any slack', 'DiMeglio and Mattis':'DiMeglio and Mattes',
 'rumenal':'ruminal', 'recumbent human insulin':'recombinant human insulin',
 'bulk composition equivalents':'bulk composition equivalence', 'exact molecular equivalents':'exact molecular equivalence',
 'functional equivalents':'functional equivalence', 'fractioning':'fractionation',
 'feudal cycles':'futile cycles', 'Feudal cycles':'Futile cycles', 'Jacquard similarity':'Jaccard similarity',
}
prepared=[]
for ext in ('txt','vtt'):
 p=Path('Why_Nutrition_Labels_Ignore_Food_Physics.'+ext)
 raw=p.read_bytes(); s=raw.decode('utf-8'); out=s; n=0
 for a,b in fixes.items():
  if a==b: continue
  n+=out.count(a); out=out.replace(a,b)
 assert re.findall(r'\r\n|\r|\n',s)==re.findall(r'\r\n|\r|\n',out)
 assert [l for l in s.splitlines() if '-->' in l]==[l for l in out.splitlines() if '-->' in l]
 prepared.append((p,raw,out.encode('utf-8'),n))
for p,raw,out,n in prepared:
 if raw!=out:
  bak=p.with_name(p.name+'.bak')
  if not bak.exists(): bak.write_bytes(raw)
  p.write_bytes(out)
 print(f'{p}: {n} corrections')
PY

