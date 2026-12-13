#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
fixes = {'Plexion': 'Flyxion',
 'Flagser': 'Flyxion',
 'the flicks and paper': 'the Flyxion paper',
 'Berkhoff': 'Birkhoff',
 'chat GPT': 'ChatGPT',
 'chat bot': 'chatbot',
 'the tech supplies here': 'the text supplies here',
 "They're essentially unlimited corporate budget": 'Their essentially '
                                                   'unlimited corporate budget',
 'Well, the vast majority of normal users': 'While the vast majority of normal '
                                            'users',
 'interact with her.': 'interact with it.',
 'To really sobering reality check.': "It's a really sobering reality check.",
 'throw our laptops in river': 'throw our laptops in a river',
 'that author is aiming for': 'the author is aiming for',
 'really bears its teeth': 'really bares its teeth',
 '$950,000 of them': '950,000 of them',
 '$50,000 of them': '50,000 of them',
 'credit worthiness': 'creditworthiness'}
prepared = []
for ext in ('txt', 'vtt'):
    p = Path('Who_Pays_When_Agents_Fail.' + ext)
    old = p.read_bytes()
    new = old.decode('utf-8')
    count = 0
    for a, b in fixes.items():
        count += new.count(a)
        new = new.replace(a, b)
    new = new.encode('utf-8')
    assert re.findall(rb'\r\n|\r|\n', old) == re.findall(rb'\r\n|\r|\n', new)
    assert [l for l in old.splitlines() if b'-->' in l] == [l for l in new.splitlines() if b'-->' in l]
    prepared.append((p, old, new, count))
for p, old, new, count in prepared:
    if old != new:
        backup = p.with_suffix(p.suffix + '.bak')
        if not backup.exists():
            backup.write_bytes(old)
        p.write_bytes(new)
    print(f'{p.name}: {count} replacements')
PY

