#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "$0")}"
python3 - <<'PY'
from pathlib import Path
import re, shutil
fixes = {
'Fleckson':'Flyxion','Flatcher':'Flyxion','Flacklin':'Flyxion','Frygson':'Flyxion','Flycrun':'Flyxion','phyoxion':'Flyxion','Phyoxion':'Flyxion',
'peers':'piers','peer':'pier','fairy':'ferry','fairies':'ferries','MEM-8':'meme',
'Tanner Edis':'Taner Edis','Strathairn':'Strathern',
'Simplicio. In the context':'Simplicius. In the context',
'dream sequence of scientific evidence':'dream sequence as scientific evidence',
'as being completely ignored':'is being completely ignored',
'four hours on end':'for hours on end','under determines':'underdetermines','Under determination':'Underdetermination',
'careful to know that historians':'careful to note that historians',
"It's very haunting thought":"It's a very haunting thought",
}
# Keep the genuine peer-to-peer expression intact.
pattern = re.compile(r'(?<![\w-])(?:'+ '|'.join(map(re.escape, sorted(fixes,key=len,reverse=True))) +r')(?![\w-])')
for ext in ('txt','vtt'):
    p=Path('When_Tools_Become_Obstacles.'+ext)
    raw=p.read_bytes(); s=raw.decode('utf-8')
    out,n=pattern.subn(lambda m: fixes[m.group()],s)
    if n:
        bak=p.with_name(p.name+'.bak')
        if not bak.exists(): shutil.copy2(p,bak)
        p.write_bytes(out.encode('utf-8'))
    print(f'{p}: {n} corrections')
PY

