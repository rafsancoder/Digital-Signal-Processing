# Lecture 6 — Practical Digital Filtering: FIR vs IIR and 50 Hz Hum Removal

**Script:** [`Lecture06_filtering.m`](Lecture06_filtering.m). It is one runnable script that makes every figure and table in this report.
**Environment:** MATLAB 26.2 (R2026b) Update 2 in MATLAB Online. The Signal Processing Toolbox is licensed; the script checks this with `license('test','Signal_Toolbox')` = 1.
**Data:** a synthetic sensor signal (Part A), and MATLAB's built-in `handel` example recording with a 50 Hz hum added (Part B). No audio files are submitted.

All numbers below were printed by the script. The tables are also saved as CSV files: `A_component_amplitudes.csv`, `A_rmse.csv` and `B_hum_measurement.csv`.

---

## Part A — Filtering a sensor signal

**Signal.** Fs = 1000 Hz, 2 s, `rng(7)`.
- Wanted signal: sin(2π·5t) + 0.35 sin(2π·12t).
- Interference: 0.35 sin(2π·50t) + 0.20 sin(2π·137t) + 0.25·randn.

**Filters.** Both are low-pass at fc = 20 Hz and applied with `filtfilt` (offline, zero phase):

| | FIR | IIR |
|---|---|---|
| Design | `fir1(60, 20/500)`, Hamming window | `butter(4, 20/500)` |
| Coefficients | 61 (b only) | 5 b + 5 a |
| One-pass gain at 12 Hz | −1.80 dB | −0.07 dB |
| One-pass gain at 20 Hz | −5.28 dB | −3.03 dB |
| One-pass attenuation at 50 Hz | −56.2 dB | −32.1 dB |
| One-pass attenuation at 137 Hz | −58.1 dB | −69.0 dB |
| Causal group delay at 5 / 12 Hz | 30.0 / 30.0 ms (constant) | 21.3 / 25.5 ms (varies) |

### Time-domain comparison (0.2 s in the middle of the record)

![Sensor time domain](A1_sensor_time.png)

Both outputs remove the fast noise and the 50/137 Hz ripple. The **IIR output (red) lies almost on top of the clean signal**. The **FIR output (blue) is visibly too small** at the peaks, for example about −1.15 instead of −1.35 near 1.145 s. It is also smoothed: the small 12 Hz "shoulder" around 1.08 s has been flattened. Neither output is shifted in time, because `filtfilt` cancels the phase delay.

### Magnitude responses

![Frequency responses](A2_sensor_freqz.png)

Solid lines show one pass of each filter. Dotted lines show the effective response of `filtfilt`, which is |H|², i.e. twice the dB value, because the signal passes through the filter twice.

- The Butterworth filter is flat up to about 10 Hz and has its −3 dB point exactly at 20 Hz.
- The `fir1` design is already at −5.3 dB at 20 Hz (`fir1` places the cutoff near the −6 dB point) and has a much wider transition band. It already attenuates the wanted 12 Hz component by 1.8 dB per pass (3.6 dB after `filtfilt`).
- Between 40 and 60 Hz the FIR stop band is deeper (about −56 dB at 50 Hz against −32 dB). Far into the stop band the IIR keeps falling (−24 dB per octave), while the FIR stays at its side-lobe level of about −55 to −60 dB.

### Spectra

![Sensor spectra](A3_sensor_spectra.png)

| Frequency | True amplitude | Noisy | FIR output | IIR output | FIR change | IIR change |
|---|---|---|---|---|---|---|
| 5 Hz (wanted) | 1.00 | 0.999 | 0.930 | 0.999 | −0.6 dB | −0.003 dB |
| 12 Hz (wanted) | 0.35 | 0.350 | 0.230 | 0.343 | −3.6 dB | −0.16 dB |
| 50 Hz (interference) | 0.35 | 0.346 | 0.00042 | 0.0014 | −58.4 dB | −48.0 dB |
| 137 Hz (interference) | 0.20 | 0.205 | 0.00013 | 0.00042 | −64.1 dB | −53.8 dB |

All four components fall exactly on 0.5 Hz bins.
- Near **5 Hz** both filters pass the signal, but the FIR loses 7 %.
- Near **12 Hz** the FIR loses a third of the amplitude (0.35 → 0.23). The IIR keeps 98 %.
- Near **50 Hz** and **137 Hz** both filters reduce the interference to below 0.5 % of its original size.

The output values at 50 and 137 Hz are partly set by the filtered random noise in those bins, so they are not a pure measurement of the filter gain. The filter responses above are the more exact numbers.

### RMSE against the known clean signal

| Signal | RMSE, whole 2 s | RMSE, 0.1–1.9 s | RMSE, first and last 0.1 s |
|---|---|---|---|
| Noisy input | 0.380 | 0.378 | 0.399 |
| FIR (order 60) | 0.106 | 0.106 | 0.099 |
| **IIR (Butterworth 4)** | **0.055** | **0.047** | 0.102 |

**What RMSE can tell you:** one number for how far an output is from the true signal. It includes both the noise that is left and any damage to the wanted signal. Here it shows that the IIR output is about twice as close to the truth as the FIR output.

**What RMSE cannot tell you:**
- *What kind* of error remains. The FIR's error is mostly lost amplitude at 12 Hz, not leftover noise.
- Whether the error matters for the application. A peak detector and a trend logger care about different errors.
- It needs a clean reference, which a real measurement does not have.
- It is an average, so a short edge problem barely changes it.

### Edge effects

![Edges](A4_sensor_edges.png)

`filtfilt` pads the signal at the ends by reflection, but both outputs still start at about −0.25 instead of 0. For the IIR filter the error in the first and last 0.1 s (0.102) is more than twice its error in the middle (0.047). Its recursive state needs time to settle. The FIR's error is about the same everywhere, because its constant amplitude loss dominates. In practice, the first and last ~50–100 ms of a filtered block should not be trusted.

### Comparison and when to use each design

- **Order and cost:** the FIR needs 61 multiply-adds per sample. The IIR needs 9, and reaches a sharper cutoff with far fewer coefficients.
- **Transition:** the Butterworth goes from flat (12 Hz) to −32 dB (50 Hz) quickly. The order-60 FIR has a wide transition that starts before 12 Hz, which is why it damages the wanted signal.
- **Interference attenuation:** both are more than 45 dB at 50 and 137 Hz after `filtfilt`. The FIR is deeper near 50 Hz, and the IIR is deeper at 137 Hz.
- **Phase:** with a causal `filter`, the FIR has an exactly linear phase: every frequency is delayed by 30 ms, so the waveform shape is kept. The IIR delay varies with frequency (21–26 ms here), which distorts the shape slightly.

**I would prefer the FIR** when the waveform shape must be preserved in real time, for example ECG or vibration pulse shapes, because of its linear phase. It is also always stable, which helps on fixed-point hardware. **I would prefer the IIR** when computing power or latency is limited and a sharp cutoff close to the wanted band is needed, as in this sensor task.

---

## Part B — Reducing a 50 Hz hum in audio

**Signal.** `load handel`: Fs = 8192 Hz (> 102 Hz, so 50 Hz can be represented), 8.92 s, mono.
- Hum added: xHum = xClean + 0.15 sin(2π·50t).
- Narrow band-stop: `butter(2, [49 51]/(Fs/2), 'stop')`. The order-2 band-stop design gives a 4th-order filter.
- Wide band-stop: `butter(2, [45 55]/(Fs/2), 'stop')`.
- Both are applied with `filtfilt`.

### Waveforms (2.0–2.1 s, same axes)

![Audio waveform](B1_audio_waveform.png)

With the hum added, a slow 50 Hz wave (5 cycles in 0.1 s) is clearly visible beneath the music, moving the whole waveform up and down by ±0.15. After the narrow band-stop the waveform looks the same as the clean one.

### Spectrum and spectrogram

![Audio spectrum](B2_audio_spectrum.png)
![Audio spectrogram](B3_audio_spectrogram.png)

The hum is a single tall line at 50 Hz (amplitude 0.15), about 20× higher than any music component below 300 Hz. In the spectrogram it is the bright horizontal line at 50 Hz that runs through the whole recording. After filtering, the line has gone from the spectrogram. Above about 60 Hz the filtered spectra lie exactly on the clean spectrum, for both filters.

### Measuring the 50 Hz amplitude

**Method:** I correlated each signal with a complex 50 Hz exponential over 0.5 s to 8.42 s (0.5 s trimmed at each end): A₅₀ = 2·|mean(x·e^(−j2π50t))|. This gives the amplitude of exactly the 50 Hz component. I also report the response of each filter at 50 Hz from `freqz`.

| Signal | 50 Hz amplitude | Relative to hum | RMS error vs clean |
|---|---|---|---|
| Clean music | 0.00013 | −61.1 dB | 0 |
| Hum added | 0.1501 | 0 dB | 0.1061 |
| Narrow stop 49–51 Hz | 0.00017 | **−58.8 dB** | **0.0015** |
| Wide stop 45–55 Hz | 0.00003 | −74.1 dB | 0.0021 |

**Filter responses at 50 Hz, one pass:** narrow −80 dB, wide −52 dB (−160 dB and −104 dB with `filtfilt`).

The narrow filter removes the hum down to the level of the music's own 50 Hz content (0.00017 against 0.00013). The wide filter also removes the music's own 50 Hz content, which is why it goes below the clean value.

The whole-record spectrum still shows a small bump near 50 Hz after the narrow filter. That comes from the start and end of the record. A 2 Hz-wide notch reacts slowly, so it needs a fraction of a second to settle; the trimmed measurement above leaves those parts out.

![Notch response](B4_notch_response.png)

### Narrow vs wide stop band

| Gain (one pass) | 45 Hz | 48 Hz | 52 Hz | 55 Hz | 60 Hz |
|---|---|---|---|---|---|
| Narrow 49–51 Hz | −0.01 dB | −0.25 dB | −0.28 dB | −0.01 dB | 0.00 dB |
| Wide 45–55 Hz | −3.0 dB | −18.0 dB | −14.4 dB | −3.0 dB | −0.34 dB |

The wide filter removes a whole 10 Hz band. That would also remove hum that drifts between 45 and 55 Hz, but it cuts any music in that band. Its error against the clean signal is 43 % larger than the narrow filter's (0.0021 against 0.0015).

For Handel the difference is small, because only 0.013 % of the music's power lies between 45 and 55 Hz. For bass-heavy music, or for speech with a low male voice, the wide band-stop would audibly thin the low end.

**Listening** (same playback gain; set `PLAY_AUDIO = true`): *(Student: describe here whether the hum is still audible after filtering and whether the music sounds different.)* Based on the measurements, the hum is reduced by about 59 dB and the music above 60 Hz is unchanged, so it should be inaudible.

---

## Report questions

**1. Why is a 20 Hz low-pass reasonable for Part A, and what does it assume?**
- The wanted components are at 5 and 12 Hz, and the nearest interference is at 50 Hz. A 20 Hz cutoff sits above the highest wanted frequency with some margin and well below 50 Hz, so a 4th-order filter can separate them.
- It **assumes that all useful sensor information lies below about 15–20 Hz**. Any real fast event, such as a sudden step, a short spike or a vibration harmonic above 20 Hz, would be smoothed away and treated as noise.

**2. Which filter gives the better result?** For this requirement (keep 5 and 12 Hz, remove 50 and 137 Hz) the **Butterworth IIR is better**. The evidence:
- **RMSE:** 0.055 against 0.106; 0.047 against 0.106 away from the edges.
- **Spectrum:** it keeps 98 % of the 12 Hz amplitude against 66 % for the FIR. Both remove the interference by more than 45 dB.
- **Time plot:** its peaks match the clean signal, while the FIR's are about 15 % too low.
- **Cost:** 10 coefficients against 61.

The FIR could match it with a higher order or a cutoff placed higher (e.g. `fir1` with fc ≈ 25 Hz), but at a higher cost.

**3. What would change for live, low-latency filtering?**
- `filtfilt` cannot be used, because it needs the future samples (the whole record). I would use a causal `filter` and process the samples as they arrive, keeping the filter state between blocks.
- The causal IIR adds about 21–26 ms delay with small phase distortion. The FIR adds a fixed 30 ms.
- To lower the latency I would use the IIR, possibly of lower order. If the phase does not matter, a minimum-phase FIR is another option.
- Only one pass is applied, so the stop-band attenuation is halved in dB: the IIR gives −32 dB at 50 Hz, not −64 dB. The order may need to increase.

**4. Why is a narrow band-stop right for a steady 50 Hz hum, and what if it drifts?**
- A steady hum occupies a single frequency, so a 2 Hz-wide notch removes it (−59 dB measured) while leaving everything from 48 Hz upward almost untouched (≤ 0.3 dB). A wide stop would remove more of the useful low-frequency sound without removing more hum.
- If the hum frequency drifts, for example 49.8–50.2 Hz on a real grid or an unstable generator, a fixed narrow notch may miss it. I would then do one of these:
  - Widen the stop band only as much as the measured drift requires.
  - Use an adaptive notch that tracks the hum frequency, e.g. from a reference signal or from the spectral peak.
  - Add notches at the harmonics (100, 150 Hz…), which real hum usually has.

**5. One limitation and one improvement.**
- **Limitation:** the interference here is ideal. The hum is a perfect sine at exactly 50 Hz with constant amplitude, and the sensor noise is white and stationary. Real mains hum drifts, contains harmonics, and changes with load. RMSE could only be calculated because a clean reference was available, which a real measurement does not have.
- **Improvement:** in a real system I would put an analog anti-aliasing filter and good shielding/grounding in front of the ADC to stop interference at the source. I would also assess the filters on recorded data with a known test input (e.g. a calibration signal), rather than on synthetic data only.

---

## AI usage

- **Tool used:** Claude
- **How I used it:** help writing the MATLAB plotting and measurement code (spectra, the 50 Hz correlation measurement, RMSE with and without the edges, group delay) and structuring this report.
- **What I verified:**
  - I ran the script in MATLAB and checked that every number in the report matches the script output and the CSV tables.
  - I checked the filter gains against the `freqz` plots: the Butterworth gain at 20 Hz is −3.0 dB, and the `fir1` gain at 20 Hz is −5.3 dB.
  - I checked that `filtfilt` doubles the dB attenuation.
  - I compared the figures with the explanations.
