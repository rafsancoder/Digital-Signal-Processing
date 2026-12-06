# Lecture 02 – Sampling and Aliasing

Script: [`Lecture02_sampling_aliasing.m`](Lecture02_sampling_aliasing.m). It ran in MATLAB R2026b (MATLAB Online) without errors.

## Objective

A vibration sensor's analog signal must be sampled before MATLAB or an AI model can process it. Using a 10 Hz sine wave as the test signal, this investigation shows how the sampling frequency fs changes the sampled signal. It finds where aliasing appears and recommends a sampling frequency for a real system.

## Nyquist Analysis

The Nyquist theorem requires fs > 2·fmax.

fmax = 10 Hz → fs,min = 2 × 10 Hz = **20 Hz**

| fs (Hz) | Samples per cycle | Nyquist satisfied? | Apparent frequency (Hz) |
|---|---|---|---|
| 15 | 1.5 | No | **5** (alias) |
| 20 | 2 | Boundary (fs = 2f) | 10, but all samples ≈ 0 |
| 25 | 2.5 | Yes | 10 |
| 50 | 5 | Yes | 10 |
| 100 | 10 | Yes | 10 |

The apparent frequency is calculated as |f − round(f/fs)·fs|. These values come from the script's table (`sampling_summary.csv`).

- **Which sampling frequencies satisfy the criterion?** 25, 50 and 100 Hz. 20 Hz is exactly on the boundary, and 15 Hz fails.
- **Is sampling exactly at the Nyquist rate recommended?** No. At fs = 20 Hz the samples fall at t = n/20, so every sample is sin(πn) = 0. The largest sample the script measured was 5.9·10⁻¹⁵, which is zero apart from rounding. The samples contain no information about the signal: with a different phase they could have any amplitude. Real signals also contain components slightly above fmax, and real anti-aliasing filters are not ideal, so a margin above 2·fmax is needed.

## Results

![Original signal](original_signal.png)

| | |
|---|---|
| ![15 Hz](sampling_15Hz.png) | ![20 Hz](sampling_20Hz.png) |
| ![25 Hz](sampling_25Hz.png) | ![50 Hz](sampling_50Hz.png) |
| ![100 Hz](sampling_100Hz.png) | |

- **15 Hz:** only 1.5 samples per cycle. The samples fit a 5 Hz sine exactly (green dashed line). The 10 Hz signal is not recognizable.
- **20 Hz:** two samples per cycle, both at the zero crossings, so the sampled signal is a flat line at 0.
- **25 Hz:** the frequency is correct, but with 2.5 samples per cycle the shape is rough. The sampled peaks reach only 0.95.
- **50 Hz:** 5 samples per cycle. The sine shape is easy to recognize.
- **100 Hz:** 10 samples per cycle. The samples follow the original curve closely.

An overview of all five is in `sampling_overview.png`.

## Aliasing Discussion

Aliasing occurs at **15 Hz**, where the 10 Hz signal appears as 5 Hz (|10 − 15| = 5 Hz). It also occurs at the **20 Hz** boundary, where the signal is lost completely.

It occurs because sampling cannot tell apart two sines whose frequencies differ by a multiple of fs: sin(2π·10·n/15) and sin(2π·(−5)·n/15) give exactly the same samples. Once the samples are taken, the alias cannot be removed, so the high frequency must be filtered out *before* sampling.

## Engineering Recommendation

I recommend **fs = 100 Hz**, i.e. 10× fmax.
- **Accuracy:** 10 samples per cycle show the waveform shape and peak level. Amplitude matters for detecting machine faults.
- **Robustness:** the margin above 20 Hz leaves room for a real anti-aliasing filter and for harmonics above 10 Hz.
- **Processing:** 100 samples per second is still a very small data rate for a microcontroller or MATLAB.

50 Hz would also work if the processing budget is tight. 25 Hz is too close to the limit.

## AI Usage

- **AI Tool Used:** Claude
- **Prompt(s):** "Write a MATLAB script that samples a 10 Hz sine at 15, 20, 25, 50 and 100 Hz, saves one figure per rate, and explains why aliasing happens."
- **Summary of AI Response:** a script that plots the dense original signal with the samples as stems, draws the alias sine when the Nyquist criterion fails, and prints a table of samples per cycle and apparent frequency. It also explained aliasing as the samples of two different sines being identical.
- **What I Modified:** I saved the PNGs in the `Lecture02` folder, as the required structure shows, and set a light figure theme for export.
- **How I Verified the Results:** I ran the script in MATLAB. I checked the alias frequency by hand (|10 − 15| = 5 Hz) and confirmed the green 5 Hz curve passes through every red sample. I confirmed that the 20 Hz samples are all ≈ 0, as sin(πn) predicts.
