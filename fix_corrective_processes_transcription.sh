#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
python3 - "${1:-.}" <<'PY'
from pathlib import Path
import sys,re
root=Path(sys.argv[1])
fixes={
'Ben-Gio, Metzger, and Ball':'Bengio, Metger, and Baum',
'Hansen':'Hanson',
'hugging face':'Hugging Face',
'its specific sensor is managed':'its specific sensors managed',
'It selects for dissection.':'It selects for deception.',
'human regulatory port':'human regulatory board',
'financial markets present-day':'financial market’s present-day',
'bridge designed to be':'bridge design to be',
'adversaria':'Adversaria',
'retrieval augmented generation':'retrieval-augmented generation',
'Retrieval Augmented Adjudication':'Retrieval-Augmented Adjudication',
"Alexei Herman's":"Alexei German's",
'of any corruptive process':'of any corrective process',
'how drew knowledge':'how true knowledge',
}
outputs=[]
for ext in ('txt','vtt'):
    p=root/f'Why_Facts_Fail_Without_Corrective_Processes.{ext}'
    raw=p.read_bytes(); s=raw.decode('utf-8'); n=0
    out=[]
    for line in s.splitlines(keepends=True):
        if '-->' not in line:
            for a,b in fixes.items():
                n+=line.count(a); line=line.replace(a,b)
        out.append(line)
    t=''.join(out)
    assert re.findall(r'\r\n|\r|\n',s)==re.findall(r'\r\n|\r|\n',t)
    assert [l for l in s.splitlines() if '-->' in l]==[l for l in t.splitlines() if '-->' in l]
    outputs.append((p,raw,t.encode('utf-8'),n))
for p,raw,new,n in outputs:
    if new!=raw:
        bak=p.with_name(p.name+'.bak')
        if not bak.exists(): bak.write_bytes(raw)
        p.write_bytes(new)
    print(f'{p.name}: {n} replacements')
PY

