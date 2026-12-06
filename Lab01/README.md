# Lab 1 — Image as a 2D Signal

Script: [`Lab01_image_as_2D_signal.m`](Lab01_image_as_2D_signal.m). It is the teacher's Lab 1 code. Lines marked `[added]` save every figure and print the numbers used below. It ran without errors in **MATLAB R2026b (MATLAB Online)** with the Image Processing Toolbox. Image: `peppers.png` (MATLAB sample image, not uploaded).

Output of the run:

```
Class: uint8 | Range: [8, 255] | Size: 384 x 512
Grey levels used: 8-bit 248, ~6-bit 62, ~4-bit 16
RMS quantization error: ~6-bit 1.86, ~4-bit 8.70 (grey levels)
Std of grey levels: original 46.6, stretched 70.5
Pixels clipped to 0 or 255 by the stretch: 36.0 %
Mean grey level: original 81.7, gamma 0.6 124.4, gamma 1.6 47.3
Downsampled size: 39 x 52
Moire stripe period after resampling: about 168 px
```

(One small fix to the Moodle code: `min(I())` became `min(I(:))`, because the colon was lost on the Moodle page.)

## 0) Load and inspect

![Original](fig0a_original_rgb.png)
![Grayscale](fig0b_grayscale.png)

The image is a 384 × 512 matrix of `uint8` values. `rgb2gray` combines R, G and B into one luminance value per pixel, so each pixel becomes one sample of a 2D signal. The values go from 8 to 255, so the image does not use the darkest levels.

## 1) Quantization

![Quantization](fig1_quantization.png)

Dividing by 4 or 16 and rounding down keeps fewer grey levels: 248 → 62 → 16. At about 6 bits the RMS error is only 1.9 grey levels, and the image looks the same as the original. At about 4 bits the step is 16 levels (RMS error 8.7). Smooth areas, such as the shading on the peppers and the background, then turn into flat bands with sudden steps (posterization). In the small exported figure the effect is easier to see when you zoom in.

## 2) Histogram and contrast stretching

![Histograms](fig2a_histograms.png)
![Contrast](fig2b_contrast.png)

- The original histogram is concentrated in the dark half (mean 81.7).
- `mat2gray` maps min→0 and max→1. The range is already 8–255, so it changes almost nothing.
- `imadjust(I,[0.2 0.8],[0 1])` is a **linear** map that spreads the input range 51–204 over the whole 0–255 range. The histogram becomes wider (standard deviation 46.6 → 70.5), so mid-tone details have more contrast. The cost is that 36 % of the pixels are clipped to pure black or white, and the details in those pixels are lost. In the stretched histogram these clipped pixels show as tall spikes at 0 and 255.

## 3) Gamma correction

![Gamma](fig3_gamma.png)

Gamma is a **nonlinear** curve, out = in^γ (on a 0–1 scale). With γ = 0.6 dark values are raised strongly, and the mean goes from 81.7 to 124.4. This brightens the image and shows detail in the shadows. With γ = 1.6 the mean drops to 47.3. Black (0) and white (1) stay where they are; only the tones between them move.

## 4) Sampling and aliasing

![Sampling](fig4_sampling.png)

`imresize(I, 0.1, 'nearest')` keeps only every 10th pixel (39 × 52) **without any low-pass filter first**. When it is upscaled again, each sample becomes a 10 × 10 block. The edges turn into staircases, and fine texture is lost or replaced by false coarse patterns.

## 5) Moiré (optional, done with a synthetic pattern)

![Moire](fig5_moire.png)

Instead of a photo I used vertical stripes with a period of 3.4 pixels (0.294 cycles/pixel). After keeping every 10th pixel, the new sampling rate is 0.1 samples/pixel, so the Nyquist limit is 0.05 cycles/pixel. That is far below 0.294. The stripes fold to |0.294 − 3·0.1| = 0.0059 cycles per original pixel, a period of about 170 pixels. The script measured **about 168 px**. These wide bands, which are not in the original, are moiré.

## 6) Reflections

1. **Bit depth vs banding.** Each bit removed halves the number of grey levels. 6 bits (62 levels) cannot be told apart from 8 bits. At 4 bits (16 levels, step 16) the smooth gradients turn into visible bands, because the eye can see a jump of 16 levels in a smooth area.
2. **Contrast stretching.** It spreads the histogram over a wider range (std 46.6 → 70.5). Neighbouring grey levels move further apart, so details in the mid-tones become easier to see. The pixels outside [0.2, 0.8] are clipped (36 % here), so the shadow and highlight details are lost.
3. **Downsampling and aliasing.** Sampling keeps the image correct only for detail below half the sampling rate (Nyquist). Keeping every 10th pixel lowers the limit to 0.05 cycles/pixel. Without a low-pass filter first, finer detail does not disappear. It folds back to a false low frequency, which gives the stair-steps and the moiré bands (0.294 → 0.0059 cycles/pixel, about 168 px in the test). `imresize` with its default antialiasing filter, or blurring before sampling, would avoid this.

## AI usage

I used Claude to help add the figure export, the numbers printed by the script and the synthetic moiré test, and to check my explanations. I ran the script in MATLAB and compared the moiré period with my hand calculation.
