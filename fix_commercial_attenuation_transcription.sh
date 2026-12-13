#!/usr/bin/env bash
set -euo pipefail
python3 - "${1:-$(dirname "$(realpath "$0")")}" <<'PY'
from pathlib import Path
import sys,re
root=Path(sys.argv[1])
fixes={
 'Flaxam':'Flyxion', 'Fleika\'s':"Flyxion's", 'Fleiken':'Flyxion', "Fliggins'":"Flyxion's", 'Fliggins':'Flyxion', 'phleoxine':'Flyxion', 'This is where reflection':'This is where Flyxion',
 'Drunowski and Spectre':'Drewnowski and Specter', 'Dennecker':'Deneckere', "Gabay's":"Gabaix's", "Leifson's":"Laibson's", 'Kaplowitz':'Caplovitz', 'Moulinathan':'Mullainathan',
 'zering in':'zeroing in', 'loss liters':'loss leaders', 'fad contents':'fat contents', 'killer calories':'kilocalories', 'the exeric populations':'the exact populations', "we're fined as":"we're fine as", 'physical stables':'physical staples', 'somehow poor.':'somehow poorer.', 'the dynamics shifts.':'the dynamic shifts.', 'or the regular version,':'of the regular version,', 'poverty-aligned':'poverty-line',
}
prepared=[]
for ext in ('txt','vtt'):
 p=root/f'How_Supermarkets_Shrink_Food_Without_Lowering_Prices.{ext}'
 raw=p.read_bytes(); s=raw.decode('utf-8'); t=s; n=0
 for a,b in fixes.items():
  n+=t.count(a); t=t.replace(a,b)
 assert re.findall(r'\r\n|\r|\n',s)==re.findall(r'\r\n|\r|\n',t)
 assert [l for l in s.splitlines() if '-->' in l]==[l for l in t.splitlines() if '-->' in l]
 prepared.append((p,raw,t.encode('utf-8'),n))
for p,raw,out,n in prepared:
 if raw!=out:
  bak=p.with_name(p.name+'.bak')
  if not bak.exists(): bak.write_bytes(raw)
  p.write_bytes(out)
 print(f'{p.name}: {n} corrections')
PY

