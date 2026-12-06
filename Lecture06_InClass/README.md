# Lecture 6 In-class — Inspect and filter a WAV file

Script: [`Lecture06_InClass_wav_filter.m`](Lecture06_InClass_wav_filter.m). It ran without errors in **MATLAB R2026b (MATLAB Online)** with the Signal Processing Toolbox. Every number below was printed by the script.

## File used

`06_speech_noise_0dB.wav` from the course audio package (`Audio_Course_Student_Package.zip`, folder `data/demo`). It is a short speech clip (Whisper's test file `jfk.flac`, MIT licence, OpenAI) with white noise added at 0 dB SNR. The clean version `05_speech.wav` from the same folder is used **only to measure** the result, not to filter.

The WAV files are not committed. To run the script, put both files in `Lecture06_InClass/audio/`.

## 1. Inspection

```
Sample rate: 16000 Hz, duration: 11.00 s, channels: 1, bits: 16
Clean speech power below 1 kHz: 73.7 %, below 3.4 kHz: 99.9 %, below 4 kHz: 100.0 %
Common gain of the noisy file: 0.818
Share of noise power above 3.4 kHz (flat noise expected 57.5 %): 57.6 %
```

![Inspection](inspection.png)

- The waveform has a high noise floor everywhere, also in the pauses between words (for example after 2.0 s).
- In the average spectrum the noise is **flat** at about −57 dB/Hz from 0 to 8 kHz. The speech is strong only below about 2–3 kHz and falls far below the noise above 3.5 kHz.
- 99.9 % of the speech power is below 3.4 kHz, but 57.6 % of the noise power is above 3.4 kHz (flat noise would give (8000 − 3400)/8000 = 57.5 %).

**Unwanted component:** broadband hiss (white noise). In the band above 3.4 kHz there is almost only noise.

## 2. Filter

- **Low-pass Butterworth, order 6, cutoff fc = 3400 Hz** (`butter(6, 3400/(fs/2))`). 3.4 kHz is the upper edge of the telephone speech band.
- Applied with `filtfilt` (zero phase, the file is processed offline), so the speech is not delayed or distorted in phase. `filtfilt` applies the filter twice, so the stop-band attenuation is doubled in dB.
- A low-pass can only remove the noise **outside** the speech band. The noise below 3.4 kHz stays, because it overlaps with the speech.

## 3. Result

![Original vs filtered](original_vs_filtered.png)

```
SNR vs clean speech: original 0.02 dB, filtered 3.98 dB (gain 3.96 dB)
Clean speech power removed by the filter itself: 0.4 %
```

SNR is the scale-invariant SNR against `05_speech.wav`.

**What changed:**
- The spectrogram above 3.4 kHz goes from noise (yellow) to almost nothing (dark blue). Below the cutoff the two spectrograms look the same, and the speech harmonics are visible in both.
- The waveform keeps the shape of the words, but the noise floor in the pauses is lower.
- The SNR improves by about **4 dB** (0.02 → 3.98 dB). The theory agrees: removing 57.6 % of the noise power gives 10·log10(1/0.424) ≈ 3.7 dB. The filter removes only 0.4 % of the speech power.

**Choice of cutoff** (same filter, other cutoffs):

| Cutoff | 2000 Hz | 2500 Hz | 3400 Hz | 4000 Hz | 5000 Hz |
|---|---|---|---|---|---|
| SNR (dB) | 5.37 | 5.09 | 3.98 | 3.28 | 2.25 |

A lower cutoff removes more noise and gives a higher SNR. But below about 3 kHz it also starts to remove consonants such as "s" and "f", so the speech sounds muffled. 3400 Hz is a compromise between removing noise and keeping the speech clear.

## Listening

Set `PLAY_AUDIO = true` to hear the original and the filtered file at the same gain.

> *Student: add your own listening note here (what the hiss sounds like before and after, and whether the speech sounds muffled).*

## AI usage

I used Claude to help write the script (the spectrogram comparison, the scale-invariant SNR and the cutoff sweep) and this explanation. I ran the script in MATLAB and checked the numbers against the figures and against the expected noise share for flat noise.
