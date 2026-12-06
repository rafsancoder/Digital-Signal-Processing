# Lab 11 – Studded Tire Checkpoint: Classical Image Processing vs YOLO

**Status: Tested.** The notebook [`studded_tire_checkpoint.ipynb`](studded_tire_checkpoint.ipynb) ran from top to bottom without errors (Python 3.10, CPU, about 3.5 minutes). All numbers in this report are copied from its outputs.

## Objective

A roadside camera must decide whether a passing car has **studded** or **non-studded** tires. This study compares:
- a classical image-processing pipeline,
- the pretrained deep-learning classifier **YOLO11n-cls** (`best.pt`, not retrained),
- hybrids of the two,

on clean images and on images degraded by motion blur, low light and sensor noise. The result is a recommendation to the city council.

## Data and setup

| Item | Value |
|---|---|
| Dataset | `dataset_v2_split` (teacher-provided): 500 images, classes `st` (studded) and `nst` (non-studded) |
| Split | train 350 (175 / 175), val 76 (38 / 38), test 74 (37 / 37), balanced |
| Image size | median 261 × 261 px. Images are resized so the longest side is at most 512 px (none here were larger) |
| Model | `best.pt`, YOLO11n-cls, classes `{0: nst, 1: st}` |
| Seeds | `SEED = 42`, a fixed seed per image for all degradations |
| Tuning | all parameters on **validation**; the test set is used once for the final numbers |

**Data audit.** 26 near-duplicate pairs (dHash), 11 of them across splits (5 val and 3 test images affected), and 1 pair with conflicting labels. The original split was kept, and this is discussed as a limitation.

![Image grid](results/part0_image_grid.png)

## Methods

1. **Classical toolbox (Part 1):** grayscale, CLAHE, 5 × 5 Gaussian, Otsu threshold, Canny (50/150), morphological opening and closing.
   **Stud-candidate detector:** CLAHE → white top-hat (elliptical structuring element) → threshold = max(Otsu, 40) → connected components → area filter. Parameters were tuned on validation by the ROC AUC of the blob count.
2. **Classical classifier (Part 2):** 4 blob statistics + HOG (128 × 128, 9 orientations, 16 × 16 cells, 2 × 2 blocks) = 1768 features → StandardScaler + RBF SVM. C was chosen on validation (C = 10, val accuracy 0.724).
3. **YOLO baseline (Part 3):** test metrics, the six most confident wrong predictions, and CPU inference time.
4. **Degradations (Part 4):**
   - horizontal motion blur 1 × L with L ∈ {5, 15, 25, 35};
   - gamma darkening + Gaussian noise (γ = 1.5 / σ = 5, γ = 2.5 / σ = 15);
   - combined "night-time speeding car" (L = 15 → γ = 2.0 → σ = 10).
5. **Restoration (Part 5):**
   - **Own FFT Wiener deconvolution:** $W = H^* / (|H|^2 + K)$, with K tuned on validation (K = 0.01, mean val PSNR 22.5 dB).
   - **Wrong-kernel test:** L = 9 and L = 21 assumed instead of 15.
   - **Low-light restoration:** inverse gamma + non-local-means denoising + CLAHE.
6. **Robustness (Part 6):** both classifiers × 7 conditions × {no preprocessing, CLAHE, matched restoration}, with 1000-resample bootstrap 95 % confidence intervals. A **paired** bootstrap was added on the same test images to decide which differences are meaningful.
7. **Decision (Part 7):** precision-recall curve, threshold chosen on validation, threshold sweep, and measured speed.

## Results

### Baselines on clean test images

| Classifier | Accuracy (95 % CI) | Precision | Recall | F1 |
|---|---|---|---|---|
| Classical HOG + blobs + SVM | 0.689 (0.581–0.797) | 0.684 | 0.703 | 0.693 |
| **YOLO11n-cls** | **0.905 (0.838–0.960)** | 0.841 | 1.000 | 0.914 |

Inference time: YOLO **8.2 ms/image**, classical 4.8 ms/image (laptop CPU, single image).

**The stud-candidate detector on its own does not separate the classes.** The best validation AUC of the blob count was 0.47. The top-hat responds to every small bright detail (sipes, gravel, snow, highlights), so the count depends more on scale and texture than on studs.

![Detector success and failure](results/part1_detector_success_failure.png)

**All 7 YOLO errors are false positives**: non-studded tires classified as studded. They are real-world photos of used winter tires with debris and sipes. Most non-studded training images are catalog photos, so the model has partly learned photo style.

![Most confident wrong predictions](results/part3_yolo_confident_wrong.png)

### Degradation and restoration (test set, mean over images)

| Condition | PSNR before (dB) | SSIM before | PSNR after restoration | SSIM after |
|---|---|---|---|---|
| blur L = 5 | 23.90 | 0.759 | 27.80 | 0.922 |
| blur L = 15 | 19.73 | 0.461 | 22.32 | 0.740 |
| blur L = 25 | 18.49 | 0.376 | 20.06 | 0.624 |
| blur L = 35 | 17.78 | 0.335 | 18.81 | 0.548 |
| dark γ = 1.5, σ = 5 | 18.58 | 0.836 | 19.40 | 0.830 |
| dark γ = 2.5, σ = 15 | 12.19 | 0.420 | 15.34 | 0.580 |
| combined | 12.63 | 0.250 | 12.35 | 0.302 |

With a wrong kernel, Wiener deconvolution produces strong ringing and ghost edges:

![Wiener with known and wrong kernel](results/part5_wiener_known_vs_wrong_kernel.png)

### Robustness

![Accuracy versus blur length](results/part6_accuracy_vs_blur.png)

YOLO accuracy, selected rows (the full table with all 46 rows is in [`results/robustness_results.csv`](results/robustness_results.csv)):

| Condition | None | CLAHE | Restoration |
|---|---|---|---|
| original | 0.905 | 0.878 | – |
| blur L = 5 | 0.905 | 0.851 | 0.932 |
| blur L = 15 | 0.703 | 0.676 | 0.865 |
| blur L = 25 | 0.595 | 0.595 | 0.743 |
| blur L = 35 | 0.568 | 0.595 | 0.662 |
| dark γ = 1.5, σ = 5 | 0.865 | 0.851 | 0.811 |
| dark γ = 2.5, σ = 15 | 0.770 | 0.878 | 0.757 |
| combined | 0.662 | 0.581 | 0.662 |

Paired bootstrap of accuracy differences (meaningful if the 95 % CI excludes 0):

| Comparison | Difference | 95 % CI | Meaningful |
|---|---|---|---|
| YOLO vs classical (original) | +0.216 | [0.095, 0.338] | yes |
| YOLO original vs blur L = 15 | +0.203 | [0.068, 0.324] | yes |
| YOLO blur L = 15: Wiener vs none | +0.162 | [0.081, 0.243] | yes |
| YOLO blur L = 25: Wiener vs none | +0.149 | [0.054, 0.243] | yes |
| YOLO dark γ = 2.5: CLAHE vs none | +0.108 | [0.041, 0.189] | yes |
| YOLO original: CLAHE vs none | −0.027 | [−0.122, 0.068] | no |
| YOLO combined: restoration vs none | 0.000 | [−0.135, 0.149] | no |

**Hybrid test:** classical preprocessing helps YOLO when it targets the actual degradation (Wiener for known blur, CLAHE for strong darkness). It does nothing on clean images, and it does not rescue the combined night-time case.

### Decision threshold

The precision-target rule gave threshold 0.476 on validation. In a threshold sweep, validation showed **no false positives already at 0.5**, but the test set has **7 false positives at 0.5**. Validation (98.7 % accuracy) was clearly easier than test (90.5 %), so a threshold tuned on validation does not guarantee zero false fines.

![Precision-recall curve](results/part7_precision_recall.png)

## Engineering recommendation memo

The same memo is in the last answer cell of the notebook and in [`memo.md`](memo.md).

### Memo to the City Council – Studded Tire Checkpoint Pilot

**Recommendation.** Use the **YOLO11n-cls model**, combined with classical restoration for motion blur and CLAHE for low light. Do **not** use it to issue fines automatically yet.

- **YOLO vs the classical pipeline:** on the 74 test images, YOLO reached **90.5 % accuracy** (95 % bootstrap CI 83.8–96.0 %, F1 0.914). The classical HOG + blob + SVM pipeline reached **68.9 %** (CI 58.1–79.7 %). The gap of 21.6 percentage points is statistically meaningful.
- **Hybrid steps:** classical processing helps the deep model in specific cases.
  - Wiener deconvolution with the correct blur kernel raised YOLO accuracy on blurred images (L = 15 px) from 70.3 % to 86.5 %.
  - CLAHE raised accuracy on strongly darkened images (γ = 2.5, noise σ = 15) from 77.0 % to 87.8 %.
  - On clean images, CLAHE made no meaningful difference.

**Which error is worse.** A false positive fines an innocent driver, so I consider it the worse error. A false negative only lets one studded tire pass a single checkpoint.
- **Test result:** at the default threshold of 0.5, YOLO made **7 false positives out of 37 non-studded tires** (precision 84.1 %) and **no false negatives**.
- **Validation:** on the validation set the same threshold gave no false positives at all, and the precision-target rule chose 0.48.
- **The threshold does not transfer:** validation was clearly easier than test (98.7 % vs 90.5 % accuracy), partly because of near-duplicate images between splits. The most confident wrong test prediction had 0.97 confidence.
- **Consequence:** no threshold chosen on validation can guarantee "no innocent driver fined". Positive detections should go to a **human reviewer** as evidence. A high threshold (for example 0.95, which kept 100 % precision and 76 % recall on validation) can be used to choose which cases are shown first.

**Where the system stops being reliable.**
- **Motion blur:** accuracy stays at about 90 % for 5 px blur. It falls to 70 % at 15 px, 60 % at 25 px and 57 % at 35 px. With Wiener restoration (known kernel), the 15 px case recovers to 86.5 %, but 35 px still gives only 66 %.
- **Lighting:** mild darkening (γ = 1.5, σ = 5) is tolerated (86.5 %).
- **Night-time combined case:** blur 15 px, γ = 2.0 and σ = 10 together give **58–66 %** whatever preprocessing is used. The lower confidence limits are 47–55 %, close to guessing. The system should not be trusted at night without better lighting or a shorter exposure.
- **Kernel assumption:** restoration only helps when the blur length is known. With a wrong assumed kernel (9 or 21 instead of 15), the Wiener filter creates strong ringing artefacts.

**Speed.** YOLO11n-cls needed **about 7–8 ms per image** on a laptop CPU (8.2 ms in the final run). This was measured locally, not on the Colab CPU the assignment names. A small edge computer would be several times slower, but even 50 ms per image is fast enough for one photo per passing car. **Running at the roadside is feasible.** The classical pipeline is faster (4.8 ms) but far less accurate.

**Data to collect next.**
1. Images from the **actual camera position**: side view, moving cars, day and night. Record the vehicle speed and exposure time, so the blur length is known for Wiener restoration.
2. Many more **non-studded winter tires photographed in the same real-world style** as the studded ones. All of YOLO's errors were real-world photos of non-studded winter tires, so the model partly relies on photo style rather than on studs.
3. A **de-duplicated** train/validation/test split and a larger test set, so that confidence intervals become narrow enough to set a fine-issuing threshold responsibly.

## Limitations

- The test set is small (74 images), so the confidence intervals are wide (±6–11 percentage points).
- Near-duplicates across splits make the estimates slightly optimistic, and validation easier than test.
- **Photo-style bias** between the classes (catalog vs real-world photos) means the accuracy may not transfer to a real roadside camera.
- Degradations are simulated. Real motion blur is not perfectly horizontal, and real noise is not perfectly Gaussian.
- The inference time was measured on a laptop CPU, not on Colab or an edge device.
- The bonus challenge pipeline was not attempted: the default CLAHE gives 0.579 val accuracy on the combined condition.

## How to run

```powershell
python -m venv .venv
.\.venv\Scripts\pip install -r requirements.txt
```

1. Put the teacher-provided `dataset_v2_split.zip` and `best.pt` in a folder and set `ZIP_PATH` and `MODEL_PATH` in the CONFIG cell. By default they are expected in `../../lab11-materials/`.
2. Run the notebook top to bottom:
   ```powershell
   .\.venv\Scripts\jupyter nbconvert --to notebook --execute --inplace studded_tire_checkpoint.ipynb
   ```
3. The notebook creates `data/original`, `data/blur`, `data/lowlight`, `data/combined` and `data/restored`. The original images are never modified.

The dataset and the generated images (about 220 MB) are **not committed**. See [`data/README.md`](data/README.md).

**How the notebook was produced:** [`build_notebook.py`](build_notebook.py) fills only the `TODO` parts of the teacher's starter notebook, adds a validation-tuning cell for the stud detector and two analysis cells (paired bootstrap, threshold sweep), and leaves the given helper and evaluation code unchanged. [`fill_answers.py`](fill_answers.py) writes the text answers into the executed notebook, and [`export_results.py`](export_results.py) saves the figures.

## AI usage

- **Tool used:** Claude (Anthropic), as a coding assistant.
- **How it was used:** it implemented the `TODO` functions of the starter notebook, ran the notebook locally, extracted the outputs and drafted the written answers and the memo from those outputs.
- **What was verified:**
  - All 10 starter self-checks pass.
  - Every number in this README and the memo was copied from the executed notebook.
  - Parameter choices (stud detector, SVM C, Wiener K, threshold) were made on validation only.
- **Student check before submitting:** *you must be able to explain every line and every number (the assignment may include an oral check). Review the notebook, re-run it, and edit the answers into your own words where needed.*

## References

- Course material: *LAB 11 – Image Processing and AI-Based Tire Classification* and the student starter notebook (Savonia, DSP 2026).
- R. C. Gonzalez and R. E. Woods, *Digital Image Processing*, 4th ed., Pearson, 2018 (top-hat, CLAHE, Wiener filtering).
- Ultralytics YOLO11 documentation, https://docs.ultralytics.com
- N. Dalal and B. Triggs, "Histograms of Oriented Gradients for Human Detection", CVPR 2005.
- B. Efron and R. Tibshirani, *An Introduction to the Bootstrap*, Chapman & Hall, 1993.
