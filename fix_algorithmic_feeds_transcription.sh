#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
rules = {
    'Akerloff': 'Akerlof',
    'Flagsheen': 'Flyxion',
    'Through-put efficiency': 'Throughput efficiency',
    "my friend's babies": "my friends' babies",
    'a drop shipped garbage': 'drop-shipped garbage',
    'The past of feed': 'The past of the feed',
    'The essay, ephemeral feeds.': 'The essay, Ephemeral Feeds.',
    "You're a joke. You try": "They're a joke. You try",
    'Hyper Reality by': 'Hyper-Reality by',
    'a souffle': 'a soufflé',
    'that souffle': 'that soufflé',
    'MEM-8': 'meme',
    'In art music,': 'In art and music,',
    'main code base': 'main codebase',
    'High fidelity realism': 'High-fidelity realism',
    'an open and tropic system': 'an open entropic system',
    'Nicholas Georgescu Rogan': 'Nicholas Georgescu-Roegen',
    'in fear seconds': 'in mere seconds',
}
rules = {a.encode(): b.encode() for a,b in rules.items() if a != b}
pattern = re.compile(rb'(?<!\w)(?:'+b'|'.join(re.escape(k) for k in sorted(rules,key=len,reverse=True))+rb')(?!\w)')
prepared=[]
for ext in ('txt','vtt'):
    p=Path('Why_Algorithmic_Feeds_Erase_Your_Memory.'+ext)
    old=p.read_bytes()
    new,n=pattern.subn(lambda m:rules[m.group()],old)
    assert re.findall(rb'\r\n|\r|\n',old)==re.findall(rb'\r\n|\r|\n',new)
    assert [l for l in old.splitlines() if b'-->' in l]==[l for l in new.splitlines() if b'-->' in l]
    prepared.append((p,old,new,n))
for p,old,new,n in prepared:
    backup=p.with_name(p.name+'.bak')
    if not backup.exists(): backup.write_bytes(old)
    if old!=new: p.write_bytes(new)
    print(f'{p}: {n} replacements')
PY

