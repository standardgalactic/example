#!/usr/bin/env bash
set -euo pipefail
cd "${1:-$(dirname -- "$0")}" 
python3 - <<'PY'
from pathlib import Path
import re, shutil
fixes = {
'Flutron':'Flyxion', 'Lydoxin':'Flyxion', 'Vlaxion':'Flyxion',
'Providence and Projection':'Provenance and Projection',
'Micromagus':'Micromegas',
'orange whey?':'orange weigh?',
'a mistaken interpretation to be corrected':'a mistaken interpretation could be corrected',
'effortlessly treat these convincing':'effortlessly create these convincing',
'for the measure of things unseen':'for The Measure of Things Unseen',
'generated from my ears':'generated for my ears',
'ELI-5':'ELI5', 'ELE 5':'ELI5',
'We can\'t just ban all sensing them.': 'We can\'t just ban all sensing then.',
'optics lenses':'optical lenses',
}
for ext in ('txt','vtt'):
    p=Path('The_Underdetermination_of_Input.'+ext)
    raw=p.read_bytes(); s=raw.decode('utf-8'); count=0
    for a,b in fixes.items():
        s,n=re.subn(re.escape(a),lambda m:b,s); count+=n
    out=s.encode('utf-8')
    assert re.findall(rb'[^\r\n]*-->[^\r\n]*',raw)==re.findall(rb'[^\r\n]*-->[^\r\n]*',out)
    assert re.findall(rb'\r\n|\r|\n',raw)==re.findall(rb'\r\n|\r|\n',out)
    if out!=raw:
        bak=p.with_name(p.name+'.bak')
        if not bak.exists(): shutil.copy2(p,bak)
        p.write_bytes(out)
    print(f'{p}: {count} corrections')
PY

