"""Writes the written answers into the "Your answer" cells of the EXECUTED notebook.
Only markdown cells are changed, so the code outputs stay exactly as produced by the run.
Every number quoted here was copied from the executed notebook outputs.

Usage:  python fill_answers.py studded_tire_checkpoint.ipynb memo.md
"""
import sys
import nbformat

nb_path, memo_path = sys.argv[1], sys.argv[2]
memo = open(memo_path, encoding="utf-8").read()

ANSWERS = [
# ---- Part 0: near-duplicates
"""✏️ **Your answer:**

The dHash audit found **26 near-duplicate pairs**. **11 of them cross splits**: 5 of 76 validation images and 3 of 74 test images have a near-duplicate in another split. One pair even has **conflicting labels**.
- **Effect:** a test image that is almost the same as a training image is partly "already seen", so the measured test accuracy is optimistic. For the 3 affected test images this can be up to ~4 percentage points. The 5 duplicated validation images may also make validation look easier than test (see Part 7: 98.7 % accuracy on val vs 90.5 % on test).
- **Fix:** group all near-duplicates (connected groups in the dHash distance graph), put each group into a single split, and check the conflicting-label pair by hand.

As required, I did not change the original data. I kept the given split and report this as a limitation.""",
# ---- Part 0: three difficulties
"""✏️ **Your answer:**

1. **Studs are tiny.** The median image is only 261 × 261 px, so a stud is often 2–4 px wide. Its size also changes a lot between close-ups and photos of a whole wheel.
2. **Bright dots that are not studs.** Winter tires without studs have dense sipes and tread-block edges. Real photos add gravel, dirt, snow and wet reflections, and all of these look like small bright points.
3. **The two classes are photographed differently.** Many non-studded images are clean catalog photos of a whole wheel on a white background, while most studded images are real-world close-ups. A model can learn this *photo style* instead of the studs. That shortcut breaks as soon as a non-studded tire is photographed in the street (see Part 3).""",
# ---- Part 1: detector success / failure
"""✏️ **Your answer:**

The candidate count is **not a good stud detector on this dataset**. During tuning on validation, the best setting (top-hat 9 × 9, area 10–150 px) reached a ROC AUC of only **0.47**. That is no better than guessing, and a value below 0.5 means non-studded images even get slightly *more* blobs.
- **Why it fails:** the white top-hat keeps *every* small bright detail, not only studs. That includes highlights on tread blocks, sipe edges, gravel, grass, snow and sidewall lettering. The failure examples show this clearly: textured non-studded winter tires and cluttered backgrounds give 416–451 blobs. Studded tires photographed from a distance give only 43–72 blobs, because their studs are smaller than the minimum area or merge with the tread.
- **Where it works:** close-ups where the studs are large and much brighter than the rubber (443–671 blobs), and clean catalog photos with a white background (42–50 blobs).

The count depends more on image scale, texture and background than on studs. A useful detector would need a fixed camera distance, plus a shape test (round, metallic centre) in addition to size.""",
# ---- Part 3: confident wrong YOLO predictions
"""✏️ **Your answer:**

YOLO made **7 errors on 74 test images, and all 7 are false positives**: a non-studded tire predicted as studded (recall 1.000, precision 0.841). The six most confident errors, with 0.62–0.97 confidence in the wrong class, share several traits:
- They are **real-world photos of used winter (friction) tires**, not catalog images.
- The framing is a close-up of the tread, like most studded training images.
- The tread has many **sipes, small stones, dirt or wet highlights**, which look like stud heads at this resolution.

The model seems to have partly learned "close-up of a worn winter tread" instead of "metal stud". This matches the photo-style bias described in Part 0.""",
# ---- Part 5: PSNR vs appearance / classifiability
"""✏️ **Your answer:**

**No, not always.**
- **Where PSNR and accuracy agree:** Wiener deconvolution with the known kernel raised PSNR at every blur level (L = 15: 19.7 → 22.3 dB, SSIM 0.46 → 0.74). It also raised YOLO accuracy at L = 15 from 0.703 to 0.865 (paired bootstrap: +0.16, 95 % CI [0.08, 0.24]).
- **Where they disagree:**
  - **dark γ = 1.5:** restoration raised PSNR (18.6 → 19.4 dB), but YOLO accuracy *fell* (0.865 → 0.811).
  - **dark γ = 2.5:** the full restoration raised PSNR the most (12.2 → 15.3 dB), but **CLAHE alone** gave the best accuracy (0.770 → 0.878, a meaningful +0.11, CI [0.04, 0.19]). CLAHE deliberately changes global contrast, so its PSNR against the original is low.
  - **Combined condition:** PSNR after restoration was slightly *lower* (12.6 → 12.3 dB) while SSIM was higher (0.25 → 0.30).
- **Wrong kernel:** an assumed L of 9 or 21 instead of 15 gives strong ringing and ghost edges. A wrong kernel adds structure that was never in the scene.

PSNR measures pixel-by-pixel fidelity to the original. It does not measure whether studs are visible, or whether the features the classifier relies on are preserved.""",
# ---- Part 6: which differences are meaningful
"""✏️ **Your answer:**

The paired bootstrap (1000 resamples on the same 74 test images) says which differences are **meaningful**:

| Comparison | Difference in accuracy | 95 % CI | Meaningful? |
|---|---|---|---|
| YOLO vs classical (original) | +0.216 | [0.095, 0.338] | yes |
| YOLO original vs blur L = 15 | +0.203 | [0.068, 0.324] | yes |
| YOLO blur L = 15: Wiener vs none | +0.162 | [0.081, 0.243] | yes |
| YOLO blur L = 25: Wiener vs none | +0.149 | [0.054, 0.243] | yes |
| YOLO dark γ = 2.5: CLAHE vs none | +0.108 | [0.041, 0.189] | yes |
| YOLO original: CLAHE vs none | −0.027 | [−0.122, 0.068] | **no** |
| YOLO combined: restoration vs none | 0.000 | [−0.135, 0.149] | **no** |

- **Original images:** CLAHE neither helps nor hurts YOLO.
- **Combined night-time condition:** every variant lies between 0.58 and 0.66. The lower confidence limits are close to 0.5 (chance level), and restoration makes no measurable difference.
- **Smaller differences** in the full results table, for example between the classical variants, are inside the noise of a 74-image test set and should not be interpreted.""",
# ---- Part 7: memo
"✏️ **Your answer:**\n\n" + memo,
]

nb = nbformat.read(nb_path, as_version=4)
targets = [c for c in nb.cells if c.cell_type == "markdown" and c.source.startswith("✏️ **Your answer:**")]
assert len(targets) == len(ANSWERS), f"found {len(targets)} answer cells, have {len(ANSWERS)} answers"
for cell, text in zip(targets, ANSWERS):
    cell.source = text
nbformat.write(nb, nb_path)
print(f"filled {len(targets)} answer cells")
