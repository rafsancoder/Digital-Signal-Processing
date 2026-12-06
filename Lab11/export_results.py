"""Exports the outputs of the executed notebook:
- every image output -> results/figXX_cellYY.png
- all text outputs   -> printed (for writing the report)

Usage:  python export_results.py studded_tire_checkpoint.ipynb
"""
import base64
import re
import sys
from pathlib import Path

import nbformat

nb = nbformat.read(sys.argv[1], as_version=4)
out_dir = Path("results")
out_dir.mkdir(exist_ok=True)

fig = 0
for ci, cell in enumerate(nb.cells):
    if cell.cell_type != "code":
        continue
    for o in cell.get("outputs", []):
        data = o.get("data", {})
        if "image/png" in data:
            fig += 1
            name = out_dir / f"fig{fig:02d}_cell{ci:02d}.png"
            name.write_bytes(base64.b64decode(data["image/png"]))
            print(f"[cell {ci}] IMAGE -> {name}")
        text = o.get("text") or data.get("text/plain")
        if o.get("output_type") == "error":
            text = f"ERROR {o.get('ename')}: {o.get('evalue')}"
        if text:
            text = re.sub(r"\x1b\[[0-9;]*m", "", text if isinstance(text, str) else "".join(text))
            print(f"[cell {ci}] {text.strip()[:3000]}")
