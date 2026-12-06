#!/usr/bin/env bash
set -euo pipefail
cd "${1:-$(dirname "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
fixes = {
    'specific buck': 'specific bug',
    'The battery and the power drill': 'The battery in the power drill',
    'recorded rate function': 'record-and-rate function',
    'Fair Work Ratings': 'Fairwork Ratings',
    'Yeah, you can just keep going.': "Yeah, you can't just keep going.",
    'The algorithm nearly pings': 'The algorithm merely pings',
    'The paper sites reports': 'The paper cites reports',
    'the law often deference to': 'the law often defers to',
    'unrenumerated eligibility labor': 'unremunerated eligibility labor',
}
results=[]
for ext in ('txt','vtt'):
    p=Path('How_Algorithms_Unbundled_Work_From_Employment.'+ext)
    original=p.read_bytes(); s=original.decode('utf-8'); n=0
    for a,b in fixes.items():
        n+=s.count(a); s=s.replace(a,b)
    assert re.findall(r'\r\n|\r|\n',original.decode('utf-8'))==re.findall(r'\r\n|\r|\n',s)
    assert [l for l in original.decode('utf-8').splitlines() if '-->' in l]==[l for l in s.splitlines() if '-->' in l]
    results.append((p,original,s.encode('utf-8'),n))
for p,original,new,n in results:
    if new!=original:
        backup=p.with_name(p.name+'.bak')
        if not backup.exists(): backup.write_bytes(original)
        p.write_bytes(new)
    print(f'{p}: {n} corrections')
PY

