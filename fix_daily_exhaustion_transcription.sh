#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 - <<'PY'
from pathlib import Path
import re, shutil
fixes = {
    'Fleischian': 'Flyxion',
    'Flakesian': 'Flyxion',
    'Flake Shin': 'Flyxion',
    'Flagship brings': 'Flyxion brings',
    'Vellugasen': 'Flyxion',
    "let's flay along": "let's play along",
    'arithmetic of these tours': 'arithmetic of these chores',
    'Menker Olsen': 'Mancur Olson',
    'Eleanor Ostrom': 'Elinor Ostrom',
    'Victoria Jordan and Myra Asinha': 'Victoria Jordan and Maire Sinha',
    'actually luxury good': 'actually a luxury good',
    'the price and lost time': 'the price in lost time',
    'Because of the institutions that set the rules operate': 'Because the institutions that set the rules operate',
    'cash-back demands': 'cash-backed demands',
    'you just bent yourself': 'you just bench yourself',
    'an autistic household': 'an autarkic household',
    'Vickery in 1977': 'Vickery in 1977',
    'Gooden in 2008': 'Goodin in 2008',
    'Bitman and Watchman': 'Bittman and Wajcman',
    'work slack message': 'work Slack message',
}
fixes = {a:b for a,b in fixes.items() if a != b}
updates=[]
for ext in ('.txt','.vtt'):
    p=Path('Why_Technology_Cannot_Fix_Daily_Exhaustion'+ext)
    raw=p.read_bytes(); source=raw.decode('utf-8'); count=0; lines=[]
    for line in source.splitlines(keepends=True):
        if '-->' not in line and line.strip().lstrip('\ufeff') != 'WEBVTT':
            for old,new in fixes.items():
                count+=line.count(old); line=line.replace(old,new)
        lines.append(line)
    result=''.join(lines)
    assert re.findall(r'\r\n|\r|\n',source)==re.findall(r'\r\n|\r|\n',result)
    assert [l for l in source.splitlines() if '-->' in l]==[l for l in result.splitlines() if '-->' in l]
    updates.append((p,raw,result.encode('utf-8'),count))
for p,raw,result,count in updates:
    if raw!=result:
        backup=p.with_name(p.name+'.bak')
        if not backup.exists(): shutil.copy2(p,backup)
        p.write_bytes(result)
    print(f'{p.name}: {count} corrections')
PY
