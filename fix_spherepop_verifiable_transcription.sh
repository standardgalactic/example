#!/usr/bin/env bash
set -euo pipefail
python3 - "${1:-$(cd -- "$(dirname -- "$0")" && pwd)}" <<'PY'
from pathlib import Path
import sys,re
root=Path(sys.argv[1])
fixes={
'An Flyxion':'And Flyxion','An affliction':'And Flyxion','Phlyoxin':'Flyxion','Vyaxian':'Flyxion','Flyad':'Flyxion','Flyxion admission':"Flyxion's admission",'SVPOP':'Spherepop','SpherePOP':'Spherepop','SpherePop':'Spherepop','Sphere Pop':'Spherepop','sphere pop':'Spherepop','spherepop':'Spherepop','Sphere Pump':'Spherepop','Spherapop':'Spherepop','pie torch':'PyTorch','perfectly rhyme sonnet':'perfectly rhymed sonnet','and reconstruct it as':'and reconstructed as','idipotent':'idempotent','Idipotent':'Idempotent','harsh lie today':'harsh light of day','Colonel':'Kernel','S-P-H-I-S-T-1':'SPHIST1','SBH1':'SPHIST1','SPS1':'SPHIST1','FNV-1A':'FNV-1a','FNV1A':'FNV-1a','Rebinding an operand through':'Rebinding an operand threw','out of order through':'out of order threw','Rope':'RoPE','rope':'RoPE','RMS norm':'RMSNorm','entire pass sequence':'entire past sequence','dimension of the factors':'dimension of the vectors','an oom':'an OOM','cache of passwords':'cache of past words','cache stale state':'cache stale state','bike comparisons':'byte comparisons','MOE':'MoE','fundamental training laws':'fundamental training loss','depth to head':'depth-two head','a finer thought experiment':'a final thought experiment','ignoring for plural noun, hairs,':'ignoring the plural noun, hares,','the old hair':'the old hare','the hairs':'the hares','Hairs plural':'Hares plural','noun, hair,':'noun, hare,','noun, hairs,':'noun, hares,','key value cache':'key-value cache','key value caches':'key-value caches','Flyad points':'Flyxion points',
}
fixes={k:v for k,v in fixes.items() if k!=v}
pat=re.compile(r'(?<!\w)(?:'+ '|'.join(re.escape(k) for k in sorted(fixes,key=len,reverse=True))+r')(?!\w)')
plans=[]
for ext in ('txt','vtt'):
 p=root/f'How_SpherePOP_Builds_Verifiable_AI.{ext}'
 raw=p.read_bytes(); s=raw.decode('utf-8'); t,n=pat.subn(lambda m:fixes[m[0]],s)
 assert re.findall(r'\r\n|\r|\n',s)==re.findall(r'\r\n|\r|\n',t)
 assert [l for l in s.splitlines() if '-->' in l]==[l for l in t.splitlines() if '-->' in l]
 plans.append((p,raw,t.encode('utf-8'),n))
for p,raw,new,n in plans:
 if n:
  bak=p.with_name(p.name+'.bak')
  if not bak.exists(): bak.write_bytes(raw)
  p.write_bytes(new)
 print(f'{p.name}: {n} corrections')
PY

