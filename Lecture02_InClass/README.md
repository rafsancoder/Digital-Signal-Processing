# Lecture 02 In-Class — Hearing and Seeing Aliasing

Script: [`Lecture02_InClass_aliasing.m`](Lecture02_InClass_aliasing.m). It uses the teacher's starter code: a 7 kHz tone at 48 kHz, downsampled with `x(1:M:end)` **without** an anti-aliasing filter, and plotted with `periodogram`.

Instead of editing `fs_low` four times, the script loops over 24, 16, 12 and 8 kHz and saves one figure for each. It also finds the strongest frequency in each spectrum automatically. Audio playback is off by default (`PLAY_AUDIO = false`). Set it to `true` to listen, and keep the volume low.

Ran in MATLAB R2026b (MATLAB Online) with the Signal Processing Toolbox.

## Results table

| Sampling frequency | Nyquist frequency | Observed peak | Aliasing |
|---|---|---|---|
| 24 kHz | 12 kHz | 7000 Hz | No |
| 16 kHz | 8 kHz | 7000 Hz | No |
| 12 kHz | 6 kHz | 5000 Hz | **Yes** |
| 8 kHz | 4 kHz | 1000 Hz | **Yes** |

The observed peak is the strongest `periodogram` bin, rounded (raw values in `results_table.csv`). It matches the theory |7000 − round(7000/fs)·fs| in every case.

## Spectrum figures

| | |
|---|---|
| ![24 kHz](spectrum_24kHz.png) | ![16 kHz](spectrum_16kHz.png) |
| ![12 kHz](spectrum_12kHz.png) | ![8 kHz](spectrum_8kHz.png) |

## Answers

1. **Which sampling frequencies represented the 7 kHz signal correctly?** 24 kHz and 16 kHz. Their Nyquist frequencies (12 and 8 kHz) are above 7 kHz, so the peak stays at 7 kHz.
2. **When did the 7 kHz signal appear as another frequency?** At 12 kHz it appeared at 5 kHz (12 − 7 = 5). At 8 kHz it appeared at 1 kHz (8 − 7 = 1).
3. **What happened when the Nyquist frequency became lower than 7 kHz?** The tone could no longer be shown at its true frequency. It folded back below the Nyquist frequency, to fs − 7 kHz, so the spectrum shows a single peak at the wrong place.
4. **Did the aliased signal sound different?** It should sound like a lower tone: 5 kHz, and at 8 kHz a much lower 1 kHz tone, instead of the original 7 kHz. *(Student: confirm this by listening with `PLAY_AUDIO = true`.)*
5. **Why can MATLAB not recover the original 7 kHz signal after aliasing?** After sampling at 12 kHz, the samples of a 7 kHz sine and a 5 kHz sine are identical, so nothing in the data shows which one was recorded. The information was lost when the samples were taken. Only a low-pass (anti-aliasing) filter *before* downsampling prevents this.

## AI Usage

- **Tool used:** Claude
- **How I used it:** to turn the starter code into a loop over the four sampling frequencies, to find the spectrum peak automatically, and to help phrase the answers.
- **What I verified or changed:** I ran it in MATLAB. I checked every observed peak against the hand calculation (7 kHz, 7 kHz, 5 kHz, 1 kHz) and looked at each spectrum figure. I kept the teacher's downsampling and plotting code unchanged.
