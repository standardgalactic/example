#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 - "$@" <<'PY'
from pathlib import Path
import re, shutil, sys
base = Path(sys.argv[1]) if len(sys.argv)>1 else Path('.')
stem = 'The_Blueprint_for_Revision-Native_Media'
rules = {
 'connecting in them in the ledger.': 'connecting them in the ledger.',
 'specific bites of silence': 'specific bytes of silence',
 'underlying bites': 'underlying bytes',
 'those bites in the new montage': 'those bytes in the new montage',
 'objective truth of the bites': 'objective truth of the bytes',
 'within variants 2 and 3': 'with invariants 2 and 3',
 'And in variant 10?': 'And invariant 10?',
 'environs.': 'invariants.',
 'of whackable': 'of whack-a-mole',
 'plate text to match': 'play text to match',
 'sponsor block': 'SponsorBlock',
 'Sponsor block': 'SponsorBlock',
 'Revision Native Media': 'Revision-Native Media',
 'revision native media': 'revision-native media',
 'the official revision native': 'the official revision-native',
 'But what revision native': 'But what revision-native',
}
updates=[]
for ext in ('.txt','.vtt'):
    p=base/(stem+ext)
    raw=p.read_bytes(); source=raw.decode('utf-8'); lines=source.splitlines(keepends=True); count=0
    for i,line in enumerate(lines):
        if '-->' in line or line.strip().lstrip('\ufeff')=='WEBVTT': continue
        for old,new in rules.items():
            count+=line.count(old); line=line.replace(old,new)
        lines[i]=line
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

