#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
rules = {
 'cannot cache.': 'cannot cash.',
 'the papeler argues': 'the paper argues',
 'Eliza': 'ELIZA',
 'Bureau of Prompt Conferred Credentials': 'Bureau of Prompt-Conferred Credentials',
 'non-identification leva': 'non-identification lemma',
 'Fleeson': 'Flyxion',
 'Fleishin': 'Flyxion',
 'Flaxam': 'Flyxion',
 "doesn't proof consciousness": "doesn't prove consciousness",
 "don't proof it": "don't prove it",
 "patience of the keyboard": "patience at the keyboard",
 'Well, a real animal,': 'While a real animal,',
 "Hofding's inequality": "Hoeffding's inequality",
 'N sub FF': 'n_eff',
 'N sub F is': 'n_eff is',
}
pattern = re.compile(b'|'.join(re.escape(k.encode()) for k in sorted(rules,key=len,reverse=True)))
changes=[]
for ext in ('txt','vtt'):
 p=Path('Why_a_Convincing_Performance_Settles_Nothing.'+ext)
 old=p.read_bytes()
 new,n=pattern.subn(lambda m:rules[m.group().decode()].encode(),old)
 assert re.findall(rb'\r\n|\r|\n',old)==re.findall(rb'\r\n|\r|\n',new)
 assert [l for l in old.splitlines() if b' --> ' in l]==[l for l in new.splitlines() if b' --> ' in l]
 changes.append((p,old,new,n))
for p,old,new,n in changes:
 if n:
  backup=p.with_name(p.name+'.bak')
  if not backup.exists(): backup.write_bytes(old)
  p.write_bytes(new)
 print(f'{p}: {n} replacements')
PY

