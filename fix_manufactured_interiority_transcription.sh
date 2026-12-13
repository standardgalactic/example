#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PYCODE'
from pathlib import Path
import re
rules = {'Phylaction': 'Flyxion', 'Fleoson': 'Flyxion', 'Frodeson': 'Flyxion', 'FLYDA': 'Flyxion', 'Flexer points': 'Flyxion points', 'Flexier admits': 'Flyxion admits', 'Jeff Cebo': 'Jeff Sebo', 'Mustafa Suleiman': 'Mustafa Suleyman', 'Anthropics specifically': 'Anthropic specifically', "Anthropics' constitution": "Anthropic's constitution", "Anthropik's constitution": "Anthropic's constitution", 'Its behavior is an independent proof of a mind.': "Its behavior isn't independent proof of a mind.", 'Partial blogs.': 'Personal blogs.', '51st date situation': '50 First Dates situation', 'paper mache': 'papier-mâché', 'Which really fascinating here': "What's really fascinating here", 'When it means the training process': 'And it means the training process', 'decisions and banking': 'decisions in banking', 'Which is a RLHF': 'Which is RLHF'}
lookup = {a.encode(): b.encode() for a,b in rules.items()}
pattern = re.compile(b'|'.join(re.escape(a) for a in sorted(lookup,key=len,reverse=True)))
stem = 'Why_Language_Models_Cannot_Suffer(1)'
if not any(Path(stem+s).exists() for s in ('.txt','.vtt')):
    stem = 'Why_Language_Models_Cannot_Suffer'
prepared = []
for suffix in ('.txt','.vtt'):
    path = Path(stem+suffix)
    original = path.read_bytes()
    revised, count = pattern.subn(lambda m: lookup[m.group()],original)
    prepared.append((path,original,revised,count))
for path,original,revised,count in prepared:
    if count:
        backup = Path(str(path)+'.bak')
        if not backup.exists():
            backup.write_bytes(original)
        path.write_bytes(revised)
    print(f'{path}: {count} replacements')
PYCODE

