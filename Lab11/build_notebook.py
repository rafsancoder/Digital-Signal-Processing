"""Builds Lab11/studded_tire_checkpoint.ipynb from the teacher's starter notebook.

Only the cells marked TODO in the starter are filled in (plus the local CONFIG
paths and the parameter-tuning cell for Part 1). The given helper functions,
seeds and evaluation code are kept unchanged.

Usage:  python build_notebook.py <starter.ipynb> <output.ipynb>
"""
import sys
import nbformat

starter, output = sys.argv[1], sys.argv[2]
nb = nbformat.read(starter, as_version=4)
cells = nb.cells


def replace_in(idx, old, new):
    src = cells[idx].source
    assert old in src, f"cell {idx}: text not found: {old[:60]!r}"
    cells[idx].source = src.replace(old, new)


# ---------------------------------------------------------------- cell 2: setup
replace_in(2, "!pip -q install ultralytics scikit-image",
           "# In Colab run:  !pip -q install ultralytics scikit-image\n"
           "# Locally the packages are installed in the project's virtual environment.")

# ---------------------------------------------------------------- cell 3: helper library
replace_in(3, 'SEED = 42\n', '''SEED = 42

# Stud-detector parameters. Defaults from the starter; overwritten in Part 1
# by the values tuned on the VALIDATION set.
STUD_PARAMS = dict(tophat_k=15, min_thr=40, min_area=6, max_area=400)
''')

replace_in(3, '''    raise NotImplementedError("stud_candidates")''', '''    gray = clahe_gray(cv2.cvtColor(bgr, cv2.COLOR_BGR2GRAY))
    # White top-hat = image minus its morphological opening: keeps bright
    # details SMALLER than the structuring element (studs) and removes the
    # larger bright areas (tread blocks, sidewall, background).
    se = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (tophat_k, tophat_k))
    tophat = cv2.morphologyEx(gray, cv2.MORPH_TOPHAT, se)
    otsu_t, _ = cv2.threshold(tophat, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)
    t = max(otsu_t, min_thr)                      # never accept a very low threshold
    _, binary = cv2.threshold(tophat, t, 255, cv2.THRESH_BINARY)
    n, _, stats, centroids = cv2.connectedComponentsWithStats(binary, connectivity=8)
    areas = stats[1:, cv2.CC_STAT_AREA]           # row 0 is the background
    keep = (areas >= min_area) & (areas <= max_area)
    kept = areas[keep].astype(float)
    feats = [int(keep.sum()),
             float(kept.mean()) if kept.size else 0.0,
             float(kept.std()) if kept.size else 0.0,
             float(kept.sum()) / gray.size]
    if debug:
        return feats, tophat, binary, centroids[1:][keep]
    return feats''')

replace_in(3, '''    raise NotImplementedError("classical_features")''', '''    blob = stud_candidates(bgr, **STUD_PARAMS)
    g = clahe_gray(cv2.cvtColor(cv2.resize(bgr, (128, 128), interpolation=cv2.INTER_AREA), cv2.COLOR_BGR2GRAY))
    h = hog(g, orientations=9, pixels_per_cell=(16, 16), cells_per_block=(2, 2))
    return np.concatenate([np.asarray(blob, float), h])''')

replace_in(3, '''    raise NotImplementedError("motion_psf")''',
           '''    return np.full((1, L), 1.0 / L, np.float32)''')
replace_in(3, '''    raise NotImplementedError("motion_blur")''',
           '''    return cv2.filter2D(img, -1, motion_psf(L), borderType=cv2.BORDER_REFLECT)''')
replace_in(3, '''    raise NotImplementedError("darken")''',
           '''    out = 255.0 * (img.astype(np.float64) / 255.0) ** gamma
    return np.clip(np.round(out), 0, 255).astype(np.uint8)   # round, so gamma = 1 is exact''')
replace_in(3, '''    raise NotImplementedError("add_noise")''',
           '''    noisy = img.astype(np.float64) + rng.normal(0.0, sigma, img.shape)
    return np.clip(np.round(noisy), 0, 255).astype(np.uint8)''')
replace_in(3, '''    raise NotImplementedError("wiener_deconv")''', '''    H = psf2otf(psf, img.shape[:2])
    W = np.conj(H) / (np.abs(H) ** 2 + K)          # Wiener filter in the frequency domain
    chans = img[..., None] if img.ndim == 2 else img
    out = np.empty(chans.shape, np.float64)
    for c in range(chans.shape[2]):
        out[..., c] = np.real(np.fft.ifft2(np.fft.fft2(chans[..., c].astype(np.float64)) * W))
    out = np.clip(np.round(out), 0, 255).astype(np.uint8)
    return out[..., 0] if img.ndim == 2 else out''')
replace_in(3, '''    raise NotImplementedError("restore_lowlight")''', '''    out = darken(img, 1.0 / gamma)                 # inverse gamma undoes the darkening
    out = cv2.fastNlMeansDenoisingColored(out, None, denoise_h, denoise_h, 7, 21)
    if use_clahe:
        out = clahe_bgr(out)
    return out''')

# ---------------------------------------------------------------- cell 5: local paths
replace_in(5, 'ZIP_PATH   = "/content/dataset_v2_split.zip"',
           'ZIP_PATH   = "../../lab11-materials/dataset_v2_split.zip"   # teacher-provided, not committed')
replace_in(5, 'MODEL_PATH = "/content/best.pt"',
           'MODEL_PATH = "../../lab11-materials/best.pt"                # teacher-provided, not committed')
replace_in(5, 'WORK       = Path("/content/data")', 'WORK       = Path("data")')

# ---------------------------------------------------------------- cell 13: toolbox
replace_in(13, '''    # TODO
    raise NotImplementedError("toolbox")''', '''    gray = cv2.cvtColor(bgr, cv2.COLOR_BGR2GRAY)
    cla = clahe_gray(gray)
    gauss = cv2.GaussianBlur(cla, (5, 5), 0)
    _, otsu = cv2.threshold(gauss, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)
    canny = cv2.Canny(gauss, 50, 150)
    k = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (5, 5))
    opening = cv2.morphologyEx(otsu, cv2.MORPH_OPEN, k)    # removes small white specks
    closing = cv2.morphologyEx(otsu, cv2.MORPH_CLOSE, k)   # fills small black holes
    return [("original", cv2.cvtColor(bgr, cv2.COLOR_BGR2RGB)), ("gray", gray), ("CLAHE", cla),
            ("Gaussian 5x5", gauss), ("Otsu threshold", otsu), ("Canny 50/150", canny),
            ("opening 5x5", opening), ("closing 5x5", closing)]''')

# ---------------------------------------------------------------- Part 1 tuning (new cell before 15)
tuning = nbformat.v4.new_code_cell('''# Tune the stud detector on the VALIDATION set only.
# Criterion: how well the blob count alone separates the two classes (ROC AUC of the count).
from sklearn.metrics import roc_auc_score
from itertools import product
rows = []
for k, a_min, a_max in product((9, 15, 21), (4, 6, 10), (150, 400)):
    p = dict(tophat_k=k, min_thr=40, min_area=a_min, max_area=a_max)
    c = [stud_candidates(im, **p)[0] for im in DATA["val"]["imgs"]]
    rows.append({**p, "val_AUC": roc_auc_score(DATA["val"]["y"], c)})
TUNE = pd.DataFrame(rows).sort_values("val_AUC", ascending=False)
display(TUNE.head(8).round(3))
best = TUNE.iloc[0]
STUD_PARAMS = dict(tophat_k=int(best.tophat_k), min_thr=40, min_area=int(best.min_area), max_area=int(best.max_area))
print("chosen on validation:", STUD_PARAMS)''')
cells.insert(15, tuning)
# (indices of later starter cells are now shifted by +1)
replace_in(16, 'stud_candidates(im)[0]', 'stud_candidates(im, **STUD_PARAMS)[0]')
replace_in(16, 'stud_candidates(v["imgs"][i], debug=True)', 'stud_candidates(v["imgs"][i], debug=True, **STUD_PARAMS)')

# ---------------------------------------------------------------- Part 2: classifier tuning (cell 19 -> 20)
replace_in(20, '''raise NotImplementedError("classifier tuning")''', '''best_acc = -1
for C in (0.1, 1, 10, 100):
    clf = make_pipeline(StandardScaler(), SVC(C=C, kernel="rbf", random_state=SEED)).fit(FE["train"], DATA["train"]["y"])
    acc = accuracy_score(DATA["val"]["y"], clf.predict(FE["val"]))
    print(f"C = {C:>5}: validation accuracy = {acc:.3f}")
    if acc > best_acc:
        best_acc, CLF, C_BEST = acc, clf, C
print("chosen C (validation):", C_BEST)''')

# ---------------------------------------------------------------- Part 3: wrong predictions (cell 21 -> 22)
replace_in(22, '''# Then answer the question below.
''', '''# Then answer the question below.
wrong = np.where(pred_y != y_te)[0]
conf_wrong = np.where(pred_y[wrong] == 1, p_y[wrong], 1 - p_y[wrong])   # confidence in the WRONG class
top = wrong[np.argsort(-conf_wrong)][:6]
print(f"YOLO wrong predictions on test: {len(wrong)} of {len(y_te)}")
if len(top):
    fig, ax = plt.subplots(1, len(top), figsize=(3.2 * len(top), 3.4), squeeze=False)
    for a, i in zip(ax[0], top):
        c = p_y[i] if pred_y[i] == 1 else 1 - p_y[i]
        a.imshow(cv2.cvtColor(DATA["test"]["imgs"][i], cv2.COLOR_BGR2RGB)); a.axis("off")
        a.set_title(f"true: {POS_NAME if y_te[i] else NEG_NAME}\\nwrong conf: {c:.2f}", fontsize=9)
    plt.tight_layout(); plt.show()
''')

# ---------------------------------------------------------------- Part 5: K tuning (cell 27 -> 28)
replace_in(28, '''raise NotImplementedError("K tuning")''', '''rows = []
for K in Ks:
    ps = [psnr_ssim(o, wiener_deconv(d, motion_psf(15), K))[0] for o, d in zip(DATA["val"]["imgs"], DEG["val"]["blur_L15"])]
    rows.append((K, np.mean(ps)))
KT = pd.DataFrame(rows, columns=["K", "mean PSNR on val (dB)"]); display(KT.round(3))
K_BEST = float(KT.iloc[KT["mean PSNR on val (dB)"].argmax()].K)
print("K_BEST (validation):", K_BEST)''')

# ---------------------------------------------------------------- Part 6 extension: paired bootstrap
# Inserted after the "Interpreting the CIs" markdown (starter cell 33 -> 34), before the answer cell.
paired = nbformat.v4.new_code_cell('''# Optional extension: PAIRED bootstrap on the same test images.
# For each resample, compute accuracy(A) - accuracy(B) on the same images. If the 95% interval of the
# difference excludes 0, the difference is meaningful at this test-set size.
def paired_diff_ci(pa, pb, y=y_te, n=1000, seed=SEED):
    rng = np.random.default_rng(seed); ca, cb = (pa == y), (pb == y)
    d = [ca[i].mean() - cb[i].mean() for i in (rng.integers(0, len(y), len(y)) for _ in range(n))]
    return np.mean(ca) - np.mean(cb), *np.quantile(d, [0.025, 0.975])

comparisons = [
    ("YOLO vs Classical (original)",        ("YOLO", "original", "none"),      ("Classical", "original", "none")),
    ("YOLO: original vs blur L15",          ("YOLO", "original", "none"),      ("YOLO", "blur_L15", "none")),
    ("YOLO blur L15: Wiener vs none",       ("YOLO", "blur_L15", "restore"),   ("YOLO", "blur_L15", "none")),
    ("YOLO blur L25: Wiener vs none",       ("YOLO", "blur_L25", "restore"),   ("YOLO", "blur_L25", "none")),
    ("YOLO original: CLAHE vs none",        ("YOLO", "original", "clahe"),     ("YOLO", "original", "none")),
    ("YOLO dark g2.5: CLAHE vs none",       ("YOLO", "dark_g2.5_s15", "clahe"), ("YOLO", "dark_g2.5_s15", "none")),
    ("YOLO combined: restore vs none",      ("YOLO", "combined", "restore"),   ("YOLO", "combined", "none")),
]
rows = []
for name, a, b in comparisons:
    d, lo, hi = paired_diff_ci(PRED[a][0], PRED[b][0])
    rows.append(dict(comparison=name, acc_difference=d, CI_low=lo, CI_high=hi, meaningful=not (lo <= 0 <= hi)))
PAIRED = pd.DataFrame(rows); display(PAIRED.round(3))''')
cells.insert(35, paired)

# ---------------------------------------------------------------- Part 7 extension: threshold sweep
# The starter Part 7 code cell is now at index 38; insert the sweep right after it.
sweep = nbformat.v4.new_code_cell('''# Threshold sweep on VALIDATION (YOLO P(studded) on original images).
# A false positive fines an innocent driver, so we look for the lowest threshold with NO false positives on val.
rows = []
for t in (0.5, 0.6, 0.7, 0.8, 0.9, 0.95, 0.99):
    pv = (p_val >= t).astype(int)
    rows.append(dict(threshold=t, FP_val=int(((pv == 1) & (y_val == 0)).sum()), FN_val=int(((pv == 0) & (y_val == 1)).sum()), **metrics(y_val, pv)))
SW = pd.DataFrame(rows); display(SW.round(3))
zero_fp = SW[SW.FP_val == 0]
T_ZERO_FP = float(zero_fp.threshold.min()) if len(zero_fp) else 0.99
print("lowest threshold with 0 false positives on val:", T_ZERO_FP)
for cond in ("original", "blur_L15", "combined"):
    pr = (PRED[("YOLO", cond, "none")][1] >= T_ZERO_FP).astype(int)
    fp = int(((pr == 1) & (y_te == 0)).sum()); fn = int(((pr == 0) & (y_te == 1)).sum())
    print(f"test {cond:9s} @T={T_ZERO_FP}: FP={fp} FN={fn}", {k: round(v, 3) for k, v in metrics(y_te, pr).items()})''')
cells.insert(39, sweep)

nbformat.write(nb, output)
print("written", output, "with", len(cells), "cells")
