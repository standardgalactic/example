#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
rules = {
 'Fleishen':'Flyxion', 'Weiksen':'Flyxion',
 'Flarek-Smill': 'Flyxion',
 'Wackenargel':'Wackernagel', 'Wackernoggle':'Wackernagel', 'Wacker-Nagel':'Wackernagel',
 'Blomquist':'Blomqvist', "Reese's":"Rees's", 'like Reese,':'like Rees,', "Ries'":"Rees'",
 'a stalk':'a stock', 'A stalk':'A stock', 'ecological stalk':'ecological stock', 'that stalk':'that stock',
 'And her estrobosirub.':'Enter Ester Boserup.', 'Well, Thomas Malthus':'While Thomas Malthus',
 'the state or humanity':'the state where humanity', 'Where it\'s orbital distance':'Or its orbital distance',
 'We would need a single extra drop':"We wouldn't need a single extra drop",
 'caring capacity':'carrying capacity', 'Stuart Kaufman':'Stuart Kauffman', 'consumer mace':'consumer base',
 'The controls for socioeconomic':'They controlled for socioeconomic', 'Atiap':'Atyap',
 'atmosphere carbon loading':'atmospheric carbon loading', 'Eleanor Ostrom':'Elinor Ostrom',
 'immediately exploded by':'immediately exploited by', 'Zeng and Meister':'Zheng and Meister', 'Gustav Arrhenius':'Gustaf Arrhenius',
 'glance over the wall':'glance over at the wall', 'solar voltaics':'photovoltaics',
}
pattern = re.compile(b'|'.join(re.escape(k.encode()) for k in sorted(rules,key=len,reverse=True)))
prepared=[]
for ext in ('txt','vtt'):
 p=Path('How_Many_Humans_Can_Earth_Support.'+ext)
 old=p.read_bytes()
 new,n=pattern.subn(lambda m:rules[m.group().decode()].encode(),old)
 assert re.findall(rb'\r\n|\r|\n',old)==re.findall(rb'\r\n|\r|\n',new)
 assert [l for l in old.splitlines() if b' --> ' in l]==[l for l in new.splitlines() if b' --> ' in l]
 prepared.append((p,old,new,n))
for p,old,new,n in prepared:
 if old!=new:
  backup=p.with_name(p.name+'.bak')
  if not backup.exists(): backup.write_bytes(old)
  p.write_bytes(new)
 print(f'{p}: {n} replacements')
PY

