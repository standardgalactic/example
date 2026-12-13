#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "$0")}"
python3 - <<'PY'
from pathlib import Path
import re
fixes = {
 'Phlyoxynon': 'Flyxion',
 'why Classian has to': 'Flyxion has to',
 "Flyxion' specific": "Flyxion's specific",
 'Utham Akumaran': 'Uthamacumaran',
 'Abraho': 'Abrahão',
 'Ma, Cao, and Shum': 'Ma, Tsao, and Shum',
 'Kuhlbach-Leibler': 'Kullback–Leibler',
 'Zlib algorithm': 'zlib algorithm',
 'Your damage system': 'Your damaged system',
 'your damage system': 'your damaged system',
 'macroscopic intonate mineral lattices': 'macroscopic infinite mineral lattices',
 'mathematically bounced the loss': 'mathematically bounds the loss',
 'ABHASH': 'A_hash',
 'Abash cost': 'A_hash cost',
 'Support Aware': 'Support-aware',
 'D-sub-sub': 'D-sub-SUP',
 'Various basically means': 'Variance basically means',
 'system A scored in 85': 'system A scored an 85',
}
base = 'Redundancy_Versus_Resilience_in_Complex_Systems'
prepared = []
for ext in ('.txt', '.vtt'):
 p = Path(base + ext)
 raw = p.read_bytes()
 old = raw.decode('utf-8')
 new = old
 count = 0
 for a,b in fixes.items():
  new,n = re.subn(re.escape(a), lambda m: b, new)
  count += n
 assert re.findall(r'\r\n|\r|\n',old) == re.findall(r'\r\n|\r|\n',new)
 assert [l for l in old.splitlines() if '-->' in l] == [l for l in new.splitlines() if '-->' in l]
 prepared.append((p,raw,new.encode('utf-8'),count))
for p,raw,new,count in prepared:
 if count:
  backup = Path(str(p)+'.bak')
  if not backup.exists(): backup.write_bytes(raw)
  p.write_bytes(new)
 print(f'{p}: {count} corrections')
PY

