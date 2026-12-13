#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
fixes = {
'pouring over this brilliant':'poring over this brilliant',
'neither sign':'neither side',
'Dana Boyd':'danah boyd',
'Irving Goffman':'Erving Goffman',
'Met is the absolute core':'That is the absolute core',
'Godel':'Gödel',
'with their lies':'with their lives',
 'time and seat':'time in seat',
'We live to think':'We love to think',
'ground air evidence':'grounded evidence',
'Joe Reese':'Joe Reis',
'nuance work':'nuanced work',
'M. Batar':'M. Bitar',
'of the steep dive':'of this deep dive',
'stage disclosures':'staged disclosures',
'incredibly expansive in terms':'incredibly expensive in terms',
"Ash's psychology study":"Asch's psychology study",
"Plato's apology":"Plato's Apology",
'in the apology, Socrates':'in the Apology, Socrates',
}
plans=[]
for ext in ('txt','vtt'):
 p=Path('The_Math_Behind_Internet_Cancel_Culture.'+ext)
 raw=p.read_bytes(); s=raw.decode('utf-8'); n=0
 for a,b in fixes.items():
  s,k=re.subn(r'(?<!\w)'+re.escape(a)+r'(?!\w)',lambda m:b,s); n+=k
 assert re.findall(r'\r\n|\r|\n',s)==re.findall(r'\r\n|\r|\n',raw.decode('utf-8'))
 assert [l for l in s.splitlines() if '-->' in l]==[l for l in raw.decode('utf-8').splitlines() if '-->' in l]
 plans.append((p,raw,s.encode('utf-8'),n))
for p,raw,out,n in plans:
 if raw!=out:
  backup=Path(str(p)+'.bak')
  if not backup.exists(): backup.write_bytes(raw)
  p.write_bytes(out)
 print(f'{p}: {n} corrections')
PY

