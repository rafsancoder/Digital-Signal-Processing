# Lab 4 — Noise and Filtering

Script: [`Lab04_noise_filtering.m`](Lab04_noise_filtering.m). It is the teacher's Lab 4 code. Lines marked `[added]` fix the random seed (`rng(1)`), save every figure and print a full metrics table. It ran without errors in **MATLAB R2026b (MATLAB Online)** with the Image Processing Toolbox. Image: `peppers.png` (MATLAB sample image, not uploaded), grey, double [0, 1].

## 1) Noise types

![Noise](fig1_noise.png)

- **Gaussian noise** (variance 0.01, σ = 0.1) is added to **every** pixel. The whole image looks grainy.
- **Salt and pepper** (density 0.05) sets **5.0 %** of the pixels to pure black or white and leaves the rest unchanged. It looks like isolated dots.

## 2) Quality metrics

```
MSE Gaussian: 0.0097 | MSE S&P: 0.0158
SNR Gaussian: 11.49 dB | SNR S&P: 9.34 dB
PSNR Gaussian: 20.15 dB | PSNR S&P: 18.00 dB
```

MSE = mean((J − I)²). SNR = 10·log10(Σ I² / Σ (J − I)²), signal power over noise power. PSNR uses the peak value 1 instead of the signal power. Salt and pepper changes few pixels, but by large amounts, so its MSE is higher.

## 3–5) Linear vs median filtering

![Avg vs median](fig4_avg_vs_median.png)
![Zoom](fig5_zoom.png)

All filters are 3 × 3 (from [`metrics.csv`](metrics.csv)):

| Filter | MSE Gaussian | PSNR Gaussian (dB) | MSE S&P | PSNR S&P (dB) |
|---|---|---|---|---|
| Noisy (no filter) | 0.00965 | 20.15 | 0.01584 | 18.00 |
| Mean | **0.00127** | **28.96** | 0.00213 | 26.71 |
| Gaussian, σ = 0.7 | 0.00184 | 27.35 | 0.00312 | 25.06 |
| Median | 0.00188 | 27.27 | **0.00013** | **38.98** |

- **Salt and pepper:** the median filter removes almost all of it (PSNR 18.0 → **39.0 dB**). The mean filter only spreads each dot into a grey 3 × 3 smudge (26.7 dB), which is visible in the zoom.
- **Gaussian noise:** the mean filter is best here (29.0 dB). The median is about as good as the small Gaussian kernel (27.3 dB). In the zoom the median result on Gaussian noise still looks grainy.
- Filtering the *clean* image shows how much each filter blurs: MSE 0.00018 for the mean and 0.00009 for the median, so the median damages edges less.

## 6) Reflections

- **Which noise does the median filter remove best? Why?** Salt and pepper. In a 3 × 3 window the few extreme values are outliers. Sorting puts them at the ends, so the median ignores them and returns a value from the real neighbours. With 5 % noise, one window rarely has enough bad pixels to change the median. Gaussian noise changes *every* pixel a little, so there are no outliers to reject, and averaging works better.
- **Why does linear filtering blur edges more?** A mean or Gaussian filter is a weighted sum. Next to an edge it mixes pixels from both sides, so a sharp step becomes a ramp. In frequency terms it is a low-pass filter, and edges are high-frequency. The median picks one of the existing values, so a step stays a step (blur MSE on the clean image: 0.00009 vs 0.00018).
- **How could adaptive filters keep detail?** Change the filtering based on the local statistics: smooth strongly where the local variance is close to the noise variance (flat areas), and weakly where it is much larger (edges). The `wiener2` filter does this. I tried it as an extra test: 5 × 5 `wiener2` on the Gaussian noise gave **PSNR 30.13 dB**, better than every fixed filter in the table. Other options are adaptive median filters, which grow the window only where needed, and bilateral or non-local-means filters.

## AI usage

I used Claude to help add the seed, the figure export, the full metrics table and the `wiener2` test, and to check my explanations. I ran the script in MATLAB, and the table above is copied from its `metrics.csv` output.
