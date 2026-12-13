#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PYTHON'
from pathlib import Path
import re
rules = {'Who_Can_Afford_to_Have_a_Conscience': {'Chad GPT': 'ChatGPT',
                                         'pegaphone': 'megaphone',
                                         'your descent': 'your dissent',
                                         'necessarily mine the canary': 'necessarily mind the '
                                                                        'canary',
                                         'affordable descent': 'affordable dissent',
                                         'principle to exit': 'principled exit',
                                         'principle departure': 'principled departure',
                                         'visible descent': 'visible dissent',
                                         'Monker Olson': 'Mancur Olson',
                                         'Rossler': 'Rössler',
                                         'under the 13': 'under 13',
                                         'sinky ship': 'sinking ship',
                                         'bale our own cabins': 'bail our own cabins',
                                         'Juliet Shor': 'Juliet Schor',
                                         'Burge Dean': 'Bursztyn',
                                         'And Elul': 'And Ellul',
                                         'refugal': 'refusal'},
 'Why_Clear_Instructions_Always_Fail': {'true to corporate environment': 'true of a corporate '
                                                                         'environment',
                                        'a mathematical plausible default': 'a mathematically '
                                                                            'plausible default',
                                        'The philosopher of Wittgenstein': 'The philosopher '
                                                                           'Wittgenstein',
                                        'Sheik and colleagues': 'Shaikh and colleagues',
                                        'Peter Nahr': 'Peter Naur'},
 'Why_Language_Models_Cannot_Suffer': {'Fleoson': 'Flyxion',
                                       "Frodeson's": "Flyxion's",
                                       'FLEIDA': 'Flyxion',
                                       'Flexer points': 'Flyxion points',
                                       'chat bot': 'chatbot',
                                       'Which really fascinating here': "What's really fascinating "
                                                                        'here',
                                       'When it means the training process': 'And it means the '
                                                                             'training process',
                                       'a 51st date situation': 'a 50 First Dates situation',
                                       'Jeff Sivo': 'Jeff Sebo',
                                       'Mustafa Suleiman': 'Mustafa Suleyman',
                                       'Anthropics Constitution': "Anthropic's constitution",
                                       'Anthropics specifically': 'Anthropic specifically',
                                       'paper mache': 'papier-mâché',
                                       'championing modernity,': 'championing model',
                                       'vital welfare.': 'welfare.'}}
prepared = []
for stem, mapping in rules.items():
    lookup = {k.encode(): v.encode() for k,v in mapping.items()}
    pattern = re.compile(b'|'.join(re.escape(k) for k in sorted(lookup,key=len,reverse=True)))
    for ext in ('.txt','.vtt'):
        p = Path(stem+ext)
        old = p.read_bytes()
        new, count = pattern.subn(lambda m: lookup[m.group()],old)
        assert re.findall(rb'\r\n|\r|\n',old) == re.findall(rb'\r\n|\r|\n',new)
        assert [l for l in old.splitlines() if b' --> ' in l] == [l for l in new.splitlines() if b' --> ' in l]
        prepared.append((p,old,new,count))
for p,old,new,count in prepared:
    if old != new:
        backup = Path(str(p)+'.bak')
        if not backup.exists(): backup.write_bytes(old)
        p.write_bytes(new)
    print(f'{p}: {count} replacements')
PYTHON

