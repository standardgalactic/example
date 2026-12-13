et -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
fixes = {
'dysflexion':'Flyxion',
'Leinster and Kobold':'Leinster and Cobbold',
'Leinster-Kobold':'Leinster-Cobbold',
'gnomic embed text':'nomic-embed-text',
"Which one's completely counter":'Which runs completely counter',
'a massive beta set':'a massive data set',
 'theoretical and mythological constraint':'theoretical and methodological constraint',
 'these managed scripts':'these manuscripts',
 'strict straight jacket':'strict straitjacket',
 'embedding junk':'embedding chunk',
 'Both editions':'Both additions',
 'The line looks great':'The lawn looks great',
 'He has no idea':'It has no idea',
 "researcher's specific experience":"researcher's specific experiments",
 'which actually built on':'which is actually built on',
 'has totally destroyed it':'is totally destroyed',
 'Spearman-Rank':'Spearman rank',
 'retrieval augmented generation':'retrieval-augmented generation',
 'bandwidth independent spherical':'bandwidth-independent spherical',
}
prepared=[]
for ext in ('txt','vtt'):
    path=Path('When_More_Variety_Means_Less_Meaning.'+ext)
    raw=path.read_bytes(); s=raw.decode('utf-8'); n=0
    for old,new in fixes.items():
        n+=s.count(old); s=s.replace(old,new)
    out=s.encode('utf-8')
    assert re.findall(rb'\r\n|\r|\n',raw)==re.findall(rb'\r\n|\r|\n',out)
    assert [l for l in raw.splitlines() if b'-->' in l]==[l for l in out.splitlines() if b'-->' in l]
    prepared.append((path,raw,out,n))
for path,raw,out,n in prepared:
    if raw!=out:
        backup=path.with_name(path.name+'.bak')
        if not backup.exists(): backup.write_bytes(raw)
        path.write_bytes(out)
    print(f'{path}: {n} corrections')
PY

