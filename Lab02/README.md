# Lab 2 — 2D Convolution & FIR Filters (Blur, Sharpen, Edges)

Script: [`Lab02_convolution_FIR.m`](Lab02_convolution_FIR.m). It is the teacher's Lab 2 code. Lines marked `[added]` save every figure and print the numbers used below. It ran without errors in **MATLAB R2026b (MATLAB Online)** with the Image Processing Toolbox. Image: `peppers.png` (MATLAB sample image, not uploaded), converted to grey and double [0, 1].

Output of the run:

```
Impulse response equals the kernel: 1 (sum 1.000)
Highest side lobe above 0.2 cyc/px: box -12.7 dB, Gaussian -10.2 dB
Max difference, 2D Gaussian vs two 1D passes: 1.7e-16
31x31 box: 2D conv 3.5 ms (961 mult/pixel), separable 0.8 ms (62 mult/pixel), max diff 7e-15
Mean gradient magnitude: original 0.1272, sharpened 0.1684
Max difference (conv2 vs imfilter with conv): 3.33067e-16
Sobel kernel: max |conv - corr| = 5.906, conv = -corr: 1
Max |replicate - circular|: border 0.139, interior 0
Max |replicate - symmetric|: border 0.068
Zero padding: mean of first row 0.104 vs replicate 0.182
```

## 1) Delta image and impulse response

![Impulse response](fig1_impulse_response.png)

Convolving a single 1 (a 2D delta) with the 3 × 3 average gives back the kernel itself: a 3 × 3 square of 1/9. The script confirms this exactly. So the kernel **is** the impulse response h[m, n] of the FIR filter. Its sum is 1, so flat areas keep their brightness.

## 2) Low-pass: box vs Gaussian, separability

![Low-pass](fig2_lowpass.png)
![Frequency responses](fig2b_frequency_response.png)

- The 3 × 3 box blurs a little. The 7 × 7 box blurs much more, and the Gaussian (σ = 1.2) is in between.
- The frequency response plot shows the difference. The box response has zeros and **side lobes**: after its first zero at 1/7 cycles/pixel it rises again to −12.7 dB, and it is still about −17 dB at 0.5 cycles/pixel. So some fine detail and noise still pass, with flipped sign, which gives a blocky blur. The Gaussian response falls smoothly, with no ripple, to below −60 dB at 0.5 cycles/pixel. (The "−10.2 dB" printed for the Gaussian is just its main lobe still falling at 0.2 cycles/pixel, not a side lobe.)
- The Gaussian kernel was built as `g1d' * g1d`. Filtering with two 1D passes gives the same result as the 2D kernel (difference 1.7·10⁻¹⁶).

## 3) Unsharp masking

![Unsharp](fig3_unsharp.png)

mask = I − blur(I) contains only the high-frequency part (edges and texture). Adding it back (gain 1) makes edges steeper: the mean gradient magnitude rises from 0.127 to 0.168. The result is clipped to [0, 1]. Noise is high-frequency too, so it is amplified as well.

## 4) Edges: Sobel and Laplacian

![Edges](fig4_edges.png)

The Sobel kernels are derivatives in one direction combined with smoothing in the other. Gx responds to vertical edges and Gy to horizontal edges, and their magnitude hypot(Gx, Gy) shows all edges. The Laplacian is a second derivative. It responds to both directions at once, but as a second derivative it is more sensitive to noise, and it gives a positive and a negative response on the two sides of each edge.

## 5) Correlation vs convolution

`conv2` and `imfilter(...,'conv')` give the same result (difference 3·10⁻¹⁶). The box kernel is symmetric, so flipping it changes nothing. I added a check with the Sobel kernel, which is not symmetric. Rotating it by 180° changes its sign, so convolution = −correlation (maximum difference 5.9). `imfilter` uses correlation by default, so this matters for kernels that are not symmetric.

## 6) Boundary handling

![Boundary](fig6_boundary.png)

The three modes differ only within 3 pixels of the border (the half-width of the 7 × 7 kernel). In the interior the difference is exactly 0.
- **replicate** repeats the edge pixel.
- **symmetric** mirrors the image at the edge. It differs from replicate by at most 0.068.
- **circular** wraps around, so the top edge is mixed with the bottom edge. It differs from replicate by up to 0.139, because the pixels near the top edge are mixed with pixels from the bottom edge.
- Zero padding, the default, would darken the border: the first-row mean is 0.104 instead of 0.182.

## 7) Reflections

1. **Why Gaussian instead of a large box?** The box has a sinc-shaped frequency response with side lobes, so it lets some high frequencies through and gives blocky artifacts. The Gaussian response is also Gaussian: it is smooth and monotonic, with no ripple, so the blur looks natural with no ringing. The amount of blur is set by one parameter, σ.
2. **Separability and cost.** A K × K kernel costs K² multiplications per pixel. Two 1D passes cost 2K. For the 31 × 31 test this is 961 vs 62 multiplications per pixel, and the time measured was 3.5 ms vs 0.8 ms, with the same result.
3. **Boundary modes.** Only pixels closer to the border than the kernel radius change. Replicate and symmetric give natural edges. Circular brings in pixels from the opposite side. Zero padding darkens the edges and corners, and corners are affected most because two sides are padded.

## AI usage

I used Claude to help add the figure export and the extra checks (frequency response, separability timing, kernel flip, boundary differences), and to check my explanations. I ran the script in MATLAB and checked the results against the theory.
