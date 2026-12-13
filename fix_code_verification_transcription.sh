#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "$0")}"
python3 - <<'PY'
from pathlib import Path
import re
fixes = {'Meyer': 'Meijer', 'cleany equality': 'Kleene equality', 'Cleany equality': 'Kleene equality', 'clean equality': 'Kleene equality', 'clean-y equality': 'Kleene equality', 'Fudo-Maro': 'Futamura', 'Futumura': 'Futamura', 'Edelman and Galley': 'Edelman and Gally', 'security advisors': 'security advisories', 'draw packets': 'drop packets', 'into the vex': 'into the mix', 'proofs of equivalent': 'proofs of equivalence', "so it's recursive self-improvement": 'so its recursive self-improvement', 'break this turns down': 'break these terms down', 'But orchestration is': 'Orchestration is', 'binding time analysis': 'binding-time analysis'}
prepared=[]
for ext in ('txt','vtt'):
 p=Path('The_Hidden_Cost_of_Code_Verification.'+ext)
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

