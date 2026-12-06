# data/

This folder is filled by `studded_tire_checkpoint.ipynb`. Its image contents are **not committed**: the dataset belongs to the course, and the generated copies total about 220 MB.

| Folder | Content | Created by |
|---|---|---|
| `original/` | the teacher's `dataset_v2_split` (train/val/test × st/nst), extracted unchanged | CONFIG cell (Part 0) |
| `blur/` | test images with motion blur L = 5, 15, 25, 35 | Part 4 |
| `lowlight/` | test images darkened with γ = 1.5 / σ = 5 and γ = 2.5 / σ = 15 | Part 4 |
| `combined/` | test images with L = 15 blur, γ = 2.0 and σ = 10 | Part 4 |
| `restored/` | Wiener and low-light restorations of every degraded test condition | Part 5 |
| `results.csv` | full robustness table (also copied to `../results/robustness_results.csv`) | Part 6 |

The original images are never overwritten. Each degraded copy is written to its own folder.
