#!/usr/bin/env bash
set -euo pipefail
python3 - "${1:-$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)}" <<'PY'
from pathlib import Path
import sys,re
root=Path(sys.argv[1])
fixes={
 'Fly Exxon':'Flyxion',
 'FlagSan':'Flyxion',
 'Flagsheen':'Flyxion',
 'A Catalog of Purple People Eaters':'A Catalogue of Purple People Eaters',
 'catalog':'catalogue',
 'Frederick Bastiat':'Frédéric Bastiat',
 'face ID':'Face ID',
 'seeding 50,000 people':'seating 50,000 people',
 'secure air gap server':'secure air-gapped server',
 'The baseline use to set':'The baseline used to set',
 "the Cadillow's example":"the catalogue's example",
 'diagnosis of meth.':'diagnosis of math.',
 'annoyance at the waist':'annoyance at the waste',
 'long after this deep dive event.':'long after this deep dive ends.',
}
plans=[]
for ext in ('txt','vtt'):
 p=root/f'Why_Our_Economy_Rewards_Structural_Waste.{ext}'
 raw=p.read_bytes(); s=raw.decode('utf-8'); n=0
 for a,b in fixes.items():
  s,k=re.subn(r'(?<!\w)'+re.escape(a)+r'(?!\w)',lambda m:b,s); n+=k
 assert re.findall(r'\r\n|\r|\n',s)==re.findall(r'\r\n|\r|\n',raw.decode('utf-8'))
 assert [l for l in s.splitlines() if '-->' in l]==[l for l in raw.decode('utf-8').splitlines() if '-->' in l]
 plans.append((p,raw,s.encode('utf-8'),n))
for p,raw,new,n in plans:
 if new!=raw:
  bak=p.with_name(p.name+'.bak')
  if not bak.exists(): bak.write_bytes(raw)
  p.write_bytes(new)
 print(f'{p.name}: {n} corrections')
PY

