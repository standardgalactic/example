#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-$(dirname -- "${BASH_SOURCE[0]}")}"
python3 - <<'PY'
from pathlib import Path
import re
fixes = {
    'Freudian': 'Flyxion',
    "Fly Sirinson's": "Flyxion's",
    'Kotspur': 'Kacper',
    'Casper from Warsaw': 'Kacper from Warsaw',
    'Katsper from Poland': 'Kacper from Poland',
    'Troop,': 'True,',
    'Hell so.': 'How so?',
    'hill numbers': 'Hill numbers',
    'Yield Farm Engine': 'YieldFarmEngine',
    'Crypto Cortex': 'CryptoCortex',
    'Chain Tensor': 'ChainTensor',
    'Token Synapse': 'TokenSynapse',
    'Mint Neural': 'MintNeural',
    'these valuable objects': 'these evaluable objects',
    'target accounts metrics': "target account's metrics",
}
plans = []
for ext in ('txt', 'vtt'):
    p = Path('How_Fake_Developers_Forged_GitHub_History.' + ext)
    original = p.read_bytes()
    revised = original
    count = 0
    for old, new in fixes.items():
        a, b = old.encode(), new.encode()
        count += revised.count(a)
        revised = revised.replace(a, b)
    assert re.findall(rb'\r\n|\r|\n', original) == re.findall(rb'\r\n|\r|\n', revised)
    assert [l for l in original.splitlines() if b'-->' in l] == [l for l in revised.splitlines() if b'-->' in l]
    plans.append((p, original, revised, count))
for p, original, revised, count in plans:
    if revised != original:
        backup = p.with_name(p.name + '.bak')
        if not backup.exists():
            backup.write_bytes(original)
        p.write_bytes(revised)
    print(f'{p}: {count} corrections')
PY

