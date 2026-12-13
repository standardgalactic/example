#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
rules = {
 'Finding_Hidden_Order_in_Shredded_Text': {
 'Latent Order and Semantic Representations':'Latent Order in Semantic Representations',
 'wall-look academic jargon':'wall of academic jargon',
 'gnomic embed text':'nomic-embed-text', 'NOMIC embed text':'nomic-embed-text',
 'Notebook LM':'NotebookLM', 'Ben-Hamini-Hockberg':'Benjamini–Hochberg',
 'And the day there':'And the data there', 'we do must be precise':'we do need to be precise',
 'centroid to the last':'centroid of the last', 'But this week is a massive question for me.':'But this raises a massive question for me.',
 'tear button':'tare button', 'press tear':'press tare', 
 'teared out ridge':'tared-out ridge', 'the BRICS':'the bricks', 'outfit in the room':'elephant in the room',
 'predicting in the timeline':'predicting the timeline', 'white space delimited':'whitespace-delimited',
 },
 'Testing_Required_Review_After_Corrections': {
 'Flyorian':'Flyxion', 'FlySawn':'Flyxion', 'Long Harness':'LongHarness', 'long harness':'LongHarness',
 'LedgerMine':'LedgerMind', 'ledger mind':'LedgerMind', 'ledger mine, Coleman':'LedgerMind control',
 'supersede it or retract it':'superseded or retracted', 'unsighted':'uncited',
 'stratum A consists of direct dependence':'stratum A consists of direct dependents',
 'stratum B contains multi-step dependence':'stratum B contains multi-step dependents',
 'stratum C, which the paper defines as interpretive dependence':'stratum C, which the paper defines as interpretive dependents',
 'Lookalike non-dependence':'Lookalike non-dependents', 'lookalike non-dependence and stratum d-cost':'lookalike non-dependents in stratum D',
 'They look alike dependents':'The lookalike non-dependents', 
 'RM C':'Arm C', "RMC's":"Arm C's", 'Armc':'Arm C', 'sighted dispositions':'cited dispositions',
 'McNamara test':'McNemar test', 'effective conclusion':'affected conclusion', 'scrub text':'scrubbed text',
 'invisible route':'invisible root', 
 }
}
# Apply literal, line-local substitutions, longest first, in a single pass.
for stem, fixes in rules.items():
    pattern = re.compile('|'.join(re.escape(k) for k in sorted(fixes,key=len,reverse=True)))
    pending=[]
    for ext in ('txt','vtt'):
        p=Path(f'{stem}.{ext}'); raw=p.read_bytes(); s=raw.decode('utf-8')
        new,n=pattern.subn(lambda m: fixes[m.group()],s)
        assert re.findall(r'\r\n|\r|\n',s)==re.findall(r'\r\n|\r|\n',new)
        assert [l for l in s.splitlines() if '-->' in l]==[l for l in new.splitlines() if '-->' in l]
        pending.append((p,raw,new.encode('utf-8'),n))
    for p,raw,new,n in pending:
        if n:
            backup=p.with_name(p.name+'.bak')
            if not backup.exists(): backup.write_bytes(raw)
            p.write_bytes(new)
        print(f'{p}: {n} replacements')
PY

