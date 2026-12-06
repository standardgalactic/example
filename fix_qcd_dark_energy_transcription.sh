#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "$0")}"
python3 - <<'PY'
from pathlib import Path
import re
names = 'Flexion Flyoxion Flyon Fluxion Phlyxion Phlyoxion flyoxin flyoxion Flaxon Flyseen FlyAxtra Flyaxon Flaxion Floxion Flyaxion Flyaxian Flagzion Phloxion Flaggsyon'.split()
fixes = {n:'Flyxion' for n in names}
fixes.update({
'Flyxion their parameters':'flexing their parameters',
'How does Flexing prove':'How does Flyxion prove',
'But Flexing addresses':'But Flyxion addresses',
'And Flexing calculates':'And Flyxion calculates',
'cosmic breaks':'cosmic brakes',
'event of dark energy':'amount of dark energy',
'dissitter':'de Sitter',
'chasmologists':'cosmologists',
'during the epics':'during the epochs',
'modified class':'modified CLASS',
'the class code':'the CLASS code',
'DESE-Baryon':'DESI baryon',
'DESE data':'DESI data',
'DES Dovecky':'DES-Dovekie',
'Chevalier, Polarski':'Chevallier, Polarski',
'Asian statistics':'Bayesian statistics',
'honest light net':'honest wide net',
"It's a pair defense.":"It's a fair defense.",
'Polychord':'PolyChord',
'parametrized post-friedman':'parametrized post-Friedmann',
'beta transition being physically':'beta transition physically',
'MEV':'MeV',
'De Sitter Hubble':'de Sitter Hubble',
'Lambda, CDM, CPL':'Lambda-CDM, CPL',
'Vandenbroek': 'van de Bruck',
'DiValentino': 'Di Valentino',
'Van Weerbis': 'Van Waerbeke',
'Zinitsky': 'Zhitnitsky',
})
# Punctuation-ending phrases need a non-word boundary instead.
pattern = re.compile(r'(?<!\w)(?:'+ '|'.join(re.escape(k) for k in sorted(fixes,key=len,reverse=True))+r')(?!\w)')
outputs=[]
for ext in ('txt','vtt'):
    p=Path('Why_QCD_Dark_Energy_Models_Fail(1).'+ext)
    if not p.exists(): p=Path('Why_QCD_Dark_Energy_Models_Fail.'+ext)
    raw=p.read_bytes(); s=raw.decode('utf-8'); count=0
    lines=[]
    for line in s.splitlines(keepends=True):
        if '-->' in line or line.strip()=='WEBVTT': lines.append(line); continue
        line,n=pattern.subn(lambda m:fixes[m.group()],line); count+=n; lines.append(line)
    out=''.join(lines)
    assert re.findall(r'\r\n|\r|\n',s)==re.findall(r'\r\n|\r|\n',out)
    assert [l for l in s.splitlines() if '-->' in l]==[l for l in out.splitlines() if '-->' in l]
    outputs.append((p,raw,out.encode('utf-8'),count))
for p,raw,out,count in outputs:
    if count:
        backup=p.with_name(p.name+'.bak')
        if not backup.exists(): backup.write_bytes(raw)
        p.write_bytes(out)
    print(f'{p.name}: {count} corrections')
PY

