# Lab 3 — Frequency-Domain Filtering with fft2

Script: [`Lab03_frequency_filtering.m`](Lab03_frequency_filtering.m). It is the teacher's Lab 3 code. Lines marked `[added]` save every figure and print the numbers used below. It ran without errors in **MATLAB R2026b (MATLAB Online)** with the Image Processing Toolbox. Image: `peppers.png` (MATLAB sample image, not uploaded), grey, 384 × 512.

Output of the run:

```
Image size: 384 x 512
Largest coefficient after fftshift at (193, 257), expected (193, 257)
Most negative lobe of impulse response: ideal -0.135, Gaussian -1e-16 (relative to peak)
Step through ideal LP (cutoff 40 of 512): overshoot 9.0 %
RMS difference, teacher settings: 0.0279
Spatial sigma equal to sigma_f = 20: 3.06 px (rows), 4.07 px (columns)
RMS difference, matched sigma + circular boundary: 1.9e-06
Kernel  7x7 : spatial 0.4 ms, FFT 3.5 ms
Kernel 63x63: spatial 1.2 ms, FFT 2.9 ms
```

## 1) Magnitude spectrum

![Spectrum](fig1_spectrum.png)
![fftshift](fig1b_fftshift.png)

`log(1 + |F|)` is needed because the DC term is many orders of magnitude larger than the rest. Most of the energy is near the centre (low frequencies: smooth shading). The faint horizontal and vertical lines through the centre come from strong straight edges and from the image borders: the DFT treats the image as periodic, so the jump between the left and right edges, and between the top and bottom, acts like an edge.

## 2) Ideal and Gaussian low-pass masks

![Masks](fig2_masks.png)

The ideal mask is 1 inside a circle of radius D0 = 40 frequency bins and 0 outside. The Gaussian mask exp(−D²/2σ²), with σ = 20 bins, falls off smoothly.

## 3) Low-pass filtering in frequency

![Low-pass](fig3_lowpass.png)
![Impulse responses](fig3b_impulse_responses.png)

Both filters blur the image. The ideal LP keeps more detail, but it puts faint ripples (rings) next to strong edges. The Gaussian LP is softer but has no rings. The impulse responses explain why: the ideal mask gives a sinc-like (Bessel) kernel with negative lobes down to −13.5 % of the peak. The Gaussian gives a Gaussian kernel that is never negative. As a 1D check, a step filtered by an ideal LP with the same cutoff overshoots by **9.0 %**, which is the Gibbs value.

## 4) High-pass via complement

![High-pass](fig4_highpass.png)

H_HP = 1 − H_LP keeps what the low-pass removes: edges, texture and noise. The flat areas become mid-grey, about zero before `mat2gray`.

## 5) Spatial vs frequency-domain Gaussian

![Spatial vs frequency](fig5_spatial_vs_freq.png)

With the teacher's settings, the two images are **not** the same (RMS difference 0.028). The frequency-domain image is clearly more blurred. The reason is that the two filters have different widths. A Gaussian with σ_f = 20 bins in frequency equals a spatial Gaussian with σ = M/(2π·σ_f) = 3.06 px (rows) and N/(2π·σ_f) = 4.07 px (columns). That is much wider than the 7-tap, σ = 1.2 kernel. I repeated the comparison with the matching σ and circular boundary handling, which is what the DFT assumes:

![Matched](fig5b_matched.png)

Now the difference is **1.9·10⁻⁶**, so the two methods give the same result. This confirms the convolution theorem: convolution in space = multiplication in frequency.

## 6) Reflections

1. **Why does the ideal LP ring?** Cutting off sharply in frequency means multiplying by a rectangle (a disk in 2D). In space this is convolution with a sinc/Bessel function, which has negative side lobes and oscillating tails. At a strong edge these lobes give an overshoot and ripples. This is the Gibbs phenomenon (9 % overshoot measured), and it does not go away as D0 changes. The Gaussian mask has no sharp edge, and its kernel is positive, so there is no ringing.
2. **What does fftshift do?** `fft2` puts the DC term at index (1, 1), so the low frequencies are split over the four corners. `fftshift` swaps the quadrants so that DC is in the centre (measured at (193, 257) = (M/2+1, N/2+1)). Frequency then grows with distance from the centre, which makes radial masks easy to build and the spectrum easy to read.
3. **When is frequency-domain filtering faster?** Direct convolution costs about K² operations per pixel for a K × K kernel. The FFT route costs about log₂(MN) per pixel and does not depend on K. In theory the FFT wins for large kernels or when the same filter is applied many times. In my test on this 384 × 512 image, `imfilter` was still faster even for a 63 × 63 kernel (1.2 ms vs 2.9 ms). MATLAB's spatial filtering is heavily optimized, and the FFT route also has to transform the image every time. The FFT is the natural choice when the filter is *defined* in frequency, such as an ideal or notch mask, or for very large kernels.

## AI usage

I used Claude to help add the figure export, the impulse-response and step checks, the matched-σ comparison and the timing test, and to check my explanations. I ran the script in MATLAB. I calculated the matching σ (384/(2π·20) = 3.06) by hand, and found that the teacher's two Gaussians had different widths.
