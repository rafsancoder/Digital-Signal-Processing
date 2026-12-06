# Lecture 03 – Convolution and Moving-Average Filtering

> **Status: Implemented, not yet tested.** The script has not been run in MATLAB yet because the local MATLAB installation is incomplete. The numbers below come from an independent NumPy check. NumPy uses a different random generator, so the noise-dependent values will differ slightly in MATLAB.

## Objective

Starting from a noisy sine wave $x[n] = \sin(0.1\pi n) + w[n]$:

1. scale it by 2,
2. delay it by 5 samples,
3. smooth it with a 5-point moving average (convolution),
4. compare 5-point and 15-point moving averages, and decide which is better.

*Requirements were reconstructed from course material; check them against the assignment sheet on Moodle.*

## Theory

| Operation | Equation |
|---|---|
| Scaling | $y[n] = a\,x[n]$ |
| Delay | $y[n] = x[n - D]$ |
| Convolution | $y[n] = \sum_k h[k]\,x[n-k]$ |
| L-point moving average | $h[n] = 1/L$ for $n = 0,\dots,L-1$ |

The impulse response $h[n]$ is the output of the system when the input is a single unit impulse $\delta[n]$. For a linear time-invariant system it describes the system completely: any output is the convolution of the input with $h$.

**Frequency response of a moving average:**

$$|H(\omega)| = \left|\frac{\sin(L\omega/2)}{L\sin(\omega/2)}\right|$$

The signal frequency is $\omega_0 = 0.1\pi$ rad/sample, a period of 20 samples:

- 5-point: $|H(\omega_0)| \approx 0.904$, so the sine keeps about 90 % of its amplitude.
- 15-point: $|H(\omega_0)| \approx 0.301$, so the sine keeps only about 30 % of its amplitude.

For white noise with standard deviation $\sigma$, an L-point average reduces the standard deviation to $\sigma/\sqrt{L}$: 0.179 (L = 5) and 0.103 (L = 15) for $\sigma = 0.4$.

## Implementation

`lecture03_convolution.m`

- `rng(1)` makes the noise reproducible.
- Delay: zeros are prepended. The script checks that `delayed(n+5) == x(n)`.
- `conv(x, h, 'same')` returns an output of the same length as the input, centred on each sample. The filter is therefore **non-causal**: it uses future samples, so it adds no delay. A real-time sensor filter cannot do this and would delay the signal by $(L-1)/2$ samples.
- **Quantitative comparison:** over samples 10–89 (exactly 4 periods, away from the edge effects), the script measures:
  - the remaining sine amplitude,
  - the root-mean-square error (RMSE) against the clean signal.
- The magnitude response of both filters is plotted with the signal frequency marked.

## How to run

Run `lecture03_convolution` in MATLAB. Base MATLAB only.

Output in `results/`: `clean_and_noisy.png`, `signal_operations.png`, `signal_delay.png`, `noise_filtering.png`, `filter_comparison.png`, `frequency_response.png`, `filter_metrics.csv`.

## Expected results (NumPy check, not MATLAB output)

| Filter | Theory gain at ω₀ | Remaining sine amplitude | Theory noise std | RMSE vs clean |
|---|---|---|---|---|
| None (noisy) | 1.000 | ≈ 0.96 | 0.400 | ≈ 0.34 |
| 5-point MA | 0.904 | ≈ 0.87 | 0.179 | **≈ 0.16** |
| 15-point MA | 0.301 | ≈ 0.29 | 0.103 | ≈ 0.51 |

## Discussion

1. **Amplitude change:** only scaling changes the amplitude, by exactly a factor of 2. Note that the noise is doubled too, so the SNR does not change.
2. **Delay:** the whole signal shifts 5 samples to the right and keeps the same shape. Real causes include processing time, communication latency and buffering.
3. **Impulse response:** $h[n]$ is the system's response to a unit impulse. For the moving average it is the set of equal weights $1/L$.
4. **Effect of convolution:** each output sample is the average of its neighbours, so the random variations partly cancel and the curve becomes smoother.
5. **5-point vs 15-point:** the 15-point filter gives a smoother output, with less noise (0.10 vs 0.18).
6. **Which removes more noise?** The 15-point filter does.
7. **Does the longer filter remove useful information?** Yes, strongly. Its window (15 samples) is close to one full period of the signal (20 samples), so it averages over most of a cycle and cancels the sine itself: only about 30 % of the amplitude remains. Its output is actually **further from the clean signal than the unfiltered noisy signal** (RMSE ≈ 0.51 vs 0.34).
8. **Recommendation:** the 5-point filter. It keeps about 90 % of the signal and more than halves the error (RMSE ≈ 0.16). A good rule is to keep the window clearly shorter than one period of the slowest signal of interest.
9. **Application:** smoothing IoT sensor readings such as temperature, pressure or accelerometer data before display or threshold detection.

## Conclusion

Moving-average filtering is convolution with a rectangular impulse response. A longer window removes more noise but also attenuates the wanted signal. The best length depends on how the window compares with the signal period, and here the 5-point filter is the better choice.

## References

- A. V. Oppenheim and R. W. Schafer, *Discrete-Time Signal Processing*, 3rd ed., Pearson, 2010, Ch. 2 and 5.
- S. W. Smith, *The Scientist and Engineer's Guide to DSP*, Ch. 15 "Moving Average Filters", dspguide.com.
- MathWorks documentation: `conv`, `rng`.

## AI assistance

The MATLAB code and this README were drafted with the help of Claude (Anthropic). The original reference repository was used only to understand the task requirements; no code or figures were copied from it. *Before submitting: review the code, run it yourself, and complete the AI-usage section in the format your course requires.*
