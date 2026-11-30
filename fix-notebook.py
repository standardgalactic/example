#!/usr/bin/env python3
import json
import sys
import uuid
from pathlib import Path

for name in sys.argv[1:]:
    path = Path(name)
    nb = json.loads(path.read_text(encoding="utf-8"))
    if nb.get("nbformat") != 4:
        print(f"skipped (not format 4): {path}")
        continue
    before = json.dumps(nb)
    for cell in nb["cells"]:
        if nb.get("nbformat_minor", 0) >= 5:
            cell.setdefault("id", uuid.uuid4().hex[:8])
        if cell["cell_type"] == "code":
            cell.setdefault("execution_count", None)
            cell.setdefault("outputs", [])
    if json.dumps(nb) != before:
        text = json.dumps(nb, indent=1, ensure_ascii=False)
        path.write_text(text + "\n", encoding="utf-8")
        print(f"fixed: {path}")
