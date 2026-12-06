# Lecture 02 – In-Class Assignment: Audio Sampling and Aliasing

> **Status: Implemented, not yet tested.** The script has not been run in MATLAB yet because the local MATLAB installation is incomplete. The expected values below were checked independently with NumPy, but they are not MATLAB output.

## Objective

Sample a 7 kHz tone at 24, 16, 12 and 8 kHz. Compare the frequency spectra, listen to the result, and find out when and why aliasing occurs.

*Requirements were reconstructed from course material; check them against the assignment sheet on Moodle. The reference repository contained no script for this task, so the code here was written from scratch.*

## Theory

- **Nyquist frequency:** $f_N = f_s/2$ is the highest frequency a sampled signal can represent. A 7 kHz tone needs $f_s > 14$ kHz.
- **Alias frequency:** a tone above $f_N$ folds back into the range $[0, f_N]$:

$$f_a = |f_0 - k f_s|, \qquad k = \text{round}(f_0 / f_s)$$

- **Spectrum:** the FFT of $N$ samples gives frequency bins spaced $f_s/N = 1/T$ apart. Here $T = 0.5$ s, so the bin spacing is 2 Hz. The tone frequencies are exact multiples of 2 Hz, so each peak falls exactly on a bin.
- A Hann window $w[n] = 0.5 - 0.5\cos(2\pi n/(N-1))$ reduces spectral leakage. The spectrum is scaled by $2/\sum w[n]$ so a sine of amplitude 1 shows a peak of about 1.

## Implementation

`lecture02_audio_aliasing.m`

- The tone is sampled directly at each rate: $x[n] = \sin(2\pi f_0 n / f_s)$.
- For each rate the script:
  - computes the one-sided amplitude spectrum,
  - finds the peak,
  - compares the peak with the theoretical $f_a$,
  - prints **CHECK PASSED/FAILED**.
- All spectra use the same 0–12 kHz axis, and the Nyquist frequency is marked as a red dashed line.
- `playAudio = true` plays each sampled tone with `sound()`. It is off by default so the script also runs without speakers.
- The Hann window is written out by hand because `hann()` needs the Signal Processing Toolbox.

## How to run

Run `lecture02_audio_aliasing` in MATLAB. Base MATLAB only. For the listening part, set `playAudio = true`.

Output in `results/`: `sampling_24kHz.png`, `sampling_16kHz.png`, `sampling_12kHz.png`, `sampling_8kHz.png`, `spectra_overview.png`, `aliasing_summary.csv`.

## Expected results (independent NumPy check, not MATLAB output)

| fs (kHz) | Nyquist (kHz) | Expected peak (kHz) | Peak found (kHz) | Aliasing |
|---|---|---|---|---|
| 24 | 12 | 7 | 7.0 | No |
| 16 | 8 | 7 | 7.0 | No |
| 12 | 6 | \|7 − 12\| = 5 | 5.0 | Yes |
| 8 | 4 | \|7 − 8\| = 1 | 1.0 | Yes |

## Discussion

1. **Correct representation:** 24 kHz and 16 kHz, because their Nyquist frequencies (12 kHz and 8 kHz) are above 7 kHz.
2. **Another frequency:** at 12 kHz the tone appears at 5 kHz, and at 8 kHz it appears at 1 kHz.
3. **Nyquist below 7 kHz:** the tone folds around $f_N$ and shows up at $f_s - f_0$, a lower frequency inside the representable range.
4. **Sound:** the aliased tones should sound clearly lower in pitch (5 kHz and 1 kHz instead of 7 kHz). *Confirm this by listening when you run the script.*
5. **Why it cannot be undone:** after sampling at 8 kHz, a 7 kHz tone and a 1 kHz tone produce exactly the same sample values. The samples contain no information about which one was the original, so no processing afterwards can recover 7 kHz. Aliasing must be prevented *before* sampling, with a high enough $f_s$ and an analog anti-aliasing low-pass filter.

## Conclusion

The FFT peaks match the folding formula exactly. A 7 kHz tone needs a sampling rate above 14 kHz. Below that, it appears at a false lower frequency that cannot be corrected after sampling.

## References

- A. V. Oppenheim and R. W. Schafer, *Discrete-Time Signal Processing*, 3rd ed., Pearson, 2010, Ch. 4 and 10.
- MathWorks documentation: `fft`, `sound`, `xline`.

## AI assistance

The MATLAB code and this README were drafted with the help of Claude (Anthropic). The original reference repository was used only to understand the task requirements; no code or figures were copied from it. *Before submitting: review the code, run it yourself, and complete the AI-usage section in the format your course requires.*
