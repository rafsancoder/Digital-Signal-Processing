# In-class exercises — Image processing

| File | What it is |
|---|---|
| [`exercises.mlx`](exercises.mlx) | Executed Live Script: one section per exercise, with outputs and short answers |
| [`exercises.pdf`](exercises.pdf) | Export of the executed Live Script, readable on GitHub without MATLAB |
| [`exercises.m`](exercises.m) | Plain-text source of the same script, from which the `.mlx` was generated |

Ran in **MATLAB R2026b (MATLAB Online)** with the Image Processing Toolbox. Images are MATLAB sample images, identified by filename and not uploaded: `cameraman.tif` (Exercises 1, 2, 4, 5), `pout.tif` (Exercise 3) and `coins.png` (Exercise 6). The noise uses `rng(0)`, so the numbers can be reproduced.

## Main numbers

| Exercise | Result |
|---|---|
| 1 Quantization | Grey levels 247 → 16 (4 bit) → 4 (2 bit) → 2 (1 bit). Downsampling by 8 with and without `imresize` differs by 31.2 grey levels (std): aliasing |
| 2 Degradations | Gaussian noise std 0.095 (additive), salt and pepper 4.9 % of pixels, motion blur 15 px at 30°, ramp 0.2–1.0 (multiplicative) |
| 3 Contrast | `pout.tif` std 23.2 → `imadjust` 69.5, `histeq` 74.8. Enlarged 40×40 patch: 55 grey levels (nearest) vs 72 (bicubic) |
| 4 Filters (PSNR, dB) | Gaussian noise 20.42 → mean 24.38, Gaussian 24.80, median 24.29. Salt and pepper 18.21 → mean 23.55, Gaussian 24.07, **median 26.94**. Blur cuts spectral energy outside radius 32 from 1.89 % to 0.12 % |
| 5 Edges | Canny σ = 1/2/3: 7816 / 4413 / 2780 edge pixels. Noisy image: 19372 → 5185 after smoothing (−73 %) |
| 6 Coins | Otsu level 0.494. 15 objects → 10 after cleaning. Largest coin: 2737 px. One dark coin is measured as only 440 px, because `imopen` breaks its ring-shaped Otsu mask before `imfill`. With `imfill` first it measures 1810 px, the same size as the other dimes |

The short answers to the "Think about" questions are in the Live Script, after each exercise.

## How to run

Open `exercises.mlx` in MATLAB (Image Processing Toolbox needed) and press **Run All**. To rebuild the `.mlx` from the plain-text source:

```matlab
matlab.internal.liveeditor.openAndSave(fullfile(pwd,'exercises.m'), fullfile(pwd,'exercises.mlx'));
matlab.internal.liveeditor.executeAndSave(fullfile(pwd,'exercises.mlx'));
export('exercises.mlx', 'exercises.pdf');
```

## AI usage

I used Claude to help write the MATLAB code and the conversion to a Live Script, and to check my answers. I ran the script in MATLAB Online. The answers are based on the numbers and figures it produced.
