# DSP Course – Assignment Analysis and Progress Tracker

Analysis date: 2026-12-06
Reference source: `eurusfox-24/Digital-Signal-Processing-CourseRepo` (HEAD `09bace8`, 68 commits, single author "EurusFox").
Local reference copy (read-only): `..\reference-CourseRepo` (git data only; see note on checkout below).

> **Important:** the reference repository is another student's completed coursework. It contains **no teacher-provided
> assignment sheets**. Every requirement below is reconstructed from that student's README files and scripts and must be
> checked against the official instructions on Moodle before any work is submitted.

## Status legend

Pending · In progress · Implemented · Tested · Completed · Blocked

## Environment blockers (apply to every assignment)

| Blocker | Effect |
|---|---|
| MATLAB R2025a install is incomplete: no `MATLAB.exe`, only the `matlab` and `shared` toolbox folders. Signal Processing, Image Processing and Deep Learning toolboxes are missing. | No assignment can reach **Tested**. |
| GitHub CLI (`gh`) is not installed, and no global git `user.name`/`user.email` is set. | The GitHub repository cannot be created or pushed yet. |
| Reference repo has **no LICENSE**. | Its code, figures and photos cannot be republished. All new work must be written independently, and no reference files may be copied. |
| A reference folder name contains `:` (`Lecture02/In-Class Assignment: ...`) and another has a trailing space (`Lecture10 /`). | The repo cannot be checked out on Windows. Files were read with `git show`. The new repo must use Windows-safe names. |

## Tracker

| # | Assignment | Topic | Toolboxes needed | Status |
|---|---|---|---|---|
| 1 | Lecture 01 | Sine-wave visualization (frequency, amplitude, noise) | Base MATLAB | Implemented (not run in MATLAB) |
| 2 | Lecture 02 – Assignment | Sampling a 10 Hz sine at 15/20/25/50/100 Hz, Nyquist | Base MATLAB | Implemented (not run in MATLAB) |
| 3 | Lecture 02 – In-class | Sampling a 7 kHz tone at 24/16/12/8 kHz, spectra, audio | Base MATLAB | Implemented (not run in MATLAB; written from scratch) |
| 4 | Lecture 03 | Scaling, delay, convolution, 5- and 15-point moving average | Base MATLAB | Implemented (not run in MATLAB) |
| 5 | Lecture 04 | Z-transform, one-sample delay, FIR `filter()` | Base MATLAB | Implemented (not run in MATLAB) |
| 6 | Lecture 08 – Ex 1 | Image representation, quantization, image aliasing | Image Processing | Pending |
| 7 | Lecture 08 – Ex 2 | Image degradation (Gaussian, salt & pepper, motion blur, lighting) | Image Processing | Pending |
| 8 | Lecture 08 – Ex 3 | Histogram, contrast stretch, gamma, equalization, interpolation | Image Processing | Pending |
| 9 | Lecture 08 – Ex 4 | Mean/Gaussian/median filtering, PSNR, 2-D FFT | Image Processing | Pending |
| 10 | Lecture 08 – Ex 5 | Sobel vs Canny edge detection, sigma, noise | Image Processing | Pending |
| 11 | Lecture 08 – Ex 6 | Otsu threshold, morphology, coin labelling and measurement | Image Processing | Pending |
| 12 | Lecture 08 – Ex 7 | Full pipeline: rice grain detection and measurement | Image Processing | Pending |
| 13 | Lecture 10 – Lab 7 | Wiener filter vs DnCNN denoising (MSE/PSNR/SSIM) | Image Processing, Deep Learning | Pending |
| 14 | Lecture 10 – Lab 8 | K-means segmentation + SqueezeNet classification | Image Processing, Deep Learning (+ SqueezeNet support package) | Pending |
| 15 | Lecture 11 – Lab 9 | Studded-tire detection without AI | Image Processing | Blocked (input images: provenance unknown) |
| 16 | Lab 11 | Studded tire, Python notebook starter | Python / Jupyter | **Blocked**: starter notebook in reference is empty (2 bytes); no instructions |
| 17 | Lecture 12 – Lab 10 | Low-light enhancement with pretrained network | Image Processing, Deep Learning | Blocked (input photo is the other student's personal image; needs your own photo) |

Lectures 05, 06, 07 and 09 have no material in the reference repo. Check Moodle for whether assignments exist for them.

## Per-assignment analysis

### 1. Lecture 01 – Signal visualization
- **Objective:** generate and plot sine waves. Compare 2/5/10 Hz and amplitudes 0.5/1/2, then add noise.
- **Theory:** x(t) = A·sin(2πft). Amplitude scales height. Frequency sets cycles per second.
- **Outputs:** `frequency_comparison.png`, `amplitude_comparison.png`, `clean_vs_noisy_signal.png`. Written answers to 9 questions.
- **Issues found in reference:** noise has no `rng` seed (figures not reproducible). The Task 1 figure is never saved. Subplots have no axis labels or units.

### 2. Lecture 02 – Sampling and aliasing
- **Objective:** sample a 10 Hz sine at 15, 20, 25, 50, 100 Hz and recommend a rate.
- **Theory:** Nyquist fs ≥ 2·fmax = 20 Hz. The alias frequency is f_a = |f − k·fs| (nearest k). At fs = 15 Hz → **5 Hz alias**.
- **Issues found:** at fs = 20 Hz, samples are sin(2π·10·k/20) = sin(πk) = **exactly 0**. The README says "may occur near zero crossings", but in fact every sample is zero and the signal is lost entirely. This is the textbook reason fs must be *strictly greater* than 2·fmax. The 15 Hz plot also does not show the 5 Hz alias waveform, which is what makes aliasing visible. Five copy-pasted blocks should be a loop.

### 3. Lecture 02 – In-class audio sampling
- **Objective:** sample a 7 kHz tone at 24/16/12/8 kHz, plot spectra and listen.
- **Theory:** aliases |7 − 12| = 5 kHz and |7 − 8| = 1 kHz (both confirmed by hand). 24 and 16 kHz are correct.
- **Issues found:** **no MATLAB script in the reference**, only figures and README. It must be written from scratch. `sound()` needs audio output; plotting should use `fft` with a correct one-sided frequency axis.

### 4. Lecture 03 – Convolution and moving average
- **Objective:** scale, delay, and filter a noisy sin(0.1πn) with 5- and 15-point moving averages.
- **Theory:** y[n] = Σ h[k]·x[n−k]. The moving-average gain is |H(ω)| = |sin(Lω/2) / (L·sin(ω/2))|.
- **Verified numerically for ω = 0.1π:** 5-point gain ≈ **0.90**, 15-point gain ≈ **0.30**. The 15-point filter therefore removes about 70 % of the *wanted* sine amplitude. The reference README only says it "changes the signal more". The new solution should state and plot this quantitatively.
- **Issues found:** the delay plot is not saved. `conv(...,'same')` is a centred (non-causal) filter and should be explained as such. `signal_operations.png` shows scaling only.

### 5. Lecture 04 – Z-transform
- **Objective:** x[n] = [1 2 1], X(z) = 1 + 2z⁻¹ + z⁻². Delay by one sample. Use the filter H(z) = 0.5 + 0.5z⁻¹, then 0.8 + 0.2z⁻¹.
- **Checked by hand:** y = [0.5 1.5 1.5 0.5] and [0.8 1.8 1.2 0.2]. Both are correct.
- **Issues found:** figures are not saved by the script; they were captured manually as screenshots. There is no automated comparison against the hand calculation.

### 6–12. Lecture 08 – Exercises 1–7 (image processing)
- Ex 1: quantization step = 256 / 2^b. Decimation `I(1:8:end,1:8:end)` vs `imresize(...,'Antialiasing',true)`.
- Ex 2: degradations. Missing `rng` seed, so the noise is not reproducible.
- Ex 3: histogram, `imadjust`, gamma 0.5/2, `histeq`, nearest vs bicubic ×4.
- Ex 4: filters + PSNR + 2-D FFT. **Several outputs the script writes (PSNR CSV, PSNR chart, FFT figure, salt & pepper comparison) are missing from the reference repo**, so its stored figures do not match its own script.
- Ex 5: Sobel/Canny. The edge-count CSV and chart are also missing.
- Ex 6: coins. The stored CSV lists object 5 with area **224 px**, while the other objects are 1850–2720 px. That object is probably a fragment, not a coin. Its area-based cleaning threshold (100 px) is too small.
- Ex 7: rice. Measured areas include 414–830 px objects, about 2–4× a typical grain (~180 px). These are **touching grains that were counted as one**, so the reported grain count is too low. A watershed or area-based split is needed.

### 13. Lecture 10 – Lab 7: Wiener vs DnCNN
- Metrics in the reference CSV look plausible (PSNR 28.1 → 32.1 (Wiener) → 32.4 dB (DnCNN)). This needs re-running to confirm.

### 14. Lecture 10 – Lab 8: K-means + SqueezeNet
- `classify` and `squeezenet` are legacy in recent releases (R2024a+ recommends `imagePretrainedNetwork` + `minibatchpredict`/`scores2label`).
- K-means cluster numbering is arbitrary, so choosing "cluster 2" is not guaranteed to select the object. The cluster should be chosen by a rule, such as the mean a* value.

### 15. Lecture 11 – Lab 9: Tire stud detector
- Hard-coded thresholds (180, 200) and no saved figures or README. The source of the two tire photos is unknown, so they cannot be redistributed unless the teacher supplied them.

### 16. Lab 11 – Python notebook
- The reference file is an empty placeholder. The teacher's starter notebook is required.

### 17. Lecture 12 – Lab 10: Low-light enhancement
- The reference sets `darkFactor = 1.0`, so the image is never darkened, which defeats the experiment. It also feeds fake RGGB channels into a network trained on packed RAW Bayer data. The input `my_image.png` is the other student's own photo and must be replaced with yours.
