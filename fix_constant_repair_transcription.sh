#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
fixes = {
 'RSVP-Tartan-Clio': 'RSVP-TARTAN-CLIO',
 'SpherePop': 'Spherepop',
 'RSVV': 'RSVP',
 'Yarn crawlers': 'Yarncrawlers',
 'yarn crawlers': 'Yarncrawlers',
 'yarn crawler': 'Yarncrawler',
 'noise lords': 'Noiselords',
 'noise lord': 'Noiselord',
 'noise lured': 'Noiselord',
 'noise-lowered': 'Noiselord',
 'Nasticus thruster': 'Nassikas thruster',
 'M-Drive': 'EmDrive',
 'Searle effect generator': 'Searl Effect Generator',
 'foundation, a stand-on.': 'foundation to stand on.',
 'The preview state': 'The previous state',
 'This works as we have': 'This work says we have',
 'fall apart and weak.': 'fall apart in a week.',
 'ceases to beat.': 'ceases to be.',
 'calls the state invariance blindness.': 'calls this state invariance blindness.',
}
prepared=[]
for ext in ('txt','vtt'):
 p=Path('Why_Reality_Runs_on_Constant_Repair.'+ext)
 old=p.read_bytes(); new=old; count=0
 for a,b in fixes.items():
  a,b=a.encode(),b.encode(); count+=new.count(a); new=new.replace(a,b)
 assert re.findall(rb'\r\n|\r|\n',old)==re.findall(rb'\r\n|\r|\n',new)
 assert [l for l in old.splitlines() if b' --> ' in l]==[l for l in new.splitlines() if b' --> ' in l]
 prepared.append((p,old,new,count))
for p,old,new,count in prepared:
 if old!=new:
  backup=p.with_name(p.name+'.bak')
  if not backup.exists(): backup.write_bytes(old)
  p.write_bytes(new)
 print(f'{p}: {count} replacements')
PY

