#!/usr/bin/env bash
set -euo pipefail
cd "${1:-$(dirname -- "$0")}" 
python3 - <<'PY'
from pathlib import Path
import re
rules = {
'The_True_Cost_of_a_Keystroke': {
'independent releger':'independent researcher','mortar cortex':'motor cortex','hair on the placement':'hand placement','demon sees that trigger':'daemon sees that trigger','So fluence':'So Flyxion','Flyshurn':'Flyxion','Karpicka':'Karpicke','get rebase':'git rebase',"It'll turn through":"It'll churn through",'uppercase n':'uppercase `N`','uppercase w':'uppercase `W`','uppercase c':'uppercase `C`','They type LS':'They type ls','Biobu':'Byobu','custom stamps on a passport':'customs stamps on a passport','hot string':'hotstring','Hot string':'Hotstring','Hot strings':'Hotstrings','started with the macroeconomy of hitting':'started with the microeconomy of hitting',
},
'Why_Your_Keyboard_Is_an_Instrument': {
'Flaxon':'Flyxion','Flexian':'Flyxion','Flychain':'Flyxion',"Let's want a practical exercise":"Let's run a practical exercise",'never, ever leads':'never, ever leaves','editors like Ed and X':'editors like ed and ex','VI was created':'vi was created','X editor':'ex editor','modalist editor':'modeless editor','interrows my flow':'interrupts my flow','C key is your change':'`c` key is your change','IW is the selector':'`iw` is the selector','Typing C I W':'Typing `ciw`','If D is delete':'If `d` is delete','typing D dollar sign':'typing `d$`','type XP':'type `xp`','Wait, XP?':'Wait, `xp`?','the X operator':'the `x` operator','the P operator':'the `p` operator','DW deletes':'`dw` deletes','Three DW':'`3dw`','Five J':'`5j`','50DD':'`50dd`','lowercase A':'lowercase `a`','uppercase A':'uppercase `A`','G- and G+':'`g-` and `g+`','quick fix list':'quickfix list','Quick fix list':'Quickfix list','slashes, carrots':'slashes, carets','myhill-nerode':'Myhill–Nerode','what the other calls':'what the author calls','back references':'backreferences','back reference':'backreference','the X language':'the ex language','invariance in document transformation':'invariants in document transformation','exclamation point IP sort':'exclamation point `ip` sort','IP is the selector':'`ip` is the selector','IP sort?':'`ip` sort?','sort is an avim command':'sort is a Vim command','homo-iconicity':'homoiconicity','Homo-iconicity':'Homoiconicity','auto-hotkey':'AutoHotkey','AutoHotKey':'AutoHotkey','VI mode':'vi mode','RUIN snippet':'`ruun` snippet','type RUNE':'type `ruun`','Biobu':'Byobu','Tmux':'tmux','Let me see if I can impact':'Let me see if I can unpack','whore triple':'Hoare triple','hot string':'hotstring','Hot string':'Hotstring','points only to X':'points only to `x`','points only to DD':'points only to `dd`','the X key to delete':'the `x` key to delete','DW to delete':'`dw` to delete','DD to delete':'`dd` to delete','guesses DD':'guesses `dd`','card says X':'card says `x`',
}}
# Keep subtitles plain text, and never match across line boundaries.
for stem, fixes in rules.items():
    for ext in ('txt','vtt'):
        p=Path(stem+'.'+ext); raw=p.read_bytes(); s=raw.decode('utf-8'); n=0
        for a,b in fixes.items():
            if '\n' in a: continue
            b=b.replace('`','')
            if a==b: continue
            s,k=re.subn(r'(?<!\w)'+re.escape(a)+r'(?!\w)',lambda m:b,s); n+=k
        assert re.findall(r'\r\n|\r|\n',s)==re.findall(r'\r\n|\r|\n',raw.decode('utf-8'))
        assert [l for l in s.splitlines() if '-->' in l]==[l for l in raw.decode('utf-8').splitlines() if '-->' in l]
        if s.encode()!=raw:
            bak=Path(str(p)+'.bak')
            if not bak.exists(): bak.write_bytes(raw)
            p.write_bytes(s.encode('utf-8'))
        print(f'{p}: {n} replacements')
PY

