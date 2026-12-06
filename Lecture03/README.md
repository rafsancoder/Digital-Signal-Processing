# Lecture 03 — Discrete-Time Signal Operations and Convolution

Script: [`Lecture03_convolution.m`](Lecture03_convolution.m). It follows the teacher's starter code (`rng(1)`, clean = sin(0.1πn), noise 0.4·randn) and runs from beginning to end in MATLAB R2026b (MATLAB Online) without errors.

| | |
|---|---|
| ![Signal operations](signal_operations.png) | ![Signal delay](signal_delay.png) |
| ![Noise filtering](noise_filtering.png) | ![Filter comparison](filter_comparison.png) |

Numbers printed by the script:

| Quantity | Value |
|---|---|
| max \|measured\| → max \|scaled\| | 1.759 → 3.517 (×2.0) |
| Length before/after delay | 101 → 106 samples |
| RMS error vs clean, noisy signal | 0.401 |
| RMS error vs clean, 5-point filter | **0.183** |
| RMS error vs clean, 15-point filter | 0.507 |
| Amplitude of the clean sine kept, 5-point | 0.904 (theory 0.904) |
| Amplitude of the clean sine kept, 15-point | 0.301 (theory 0.301) |

The RMS errors are computed on samples 8–94, to leave out the edge effect of `'same'`. The theoretical amplitude kept by an L-point moving average at ω = 0.1π is |sin(Lω/2) / (L·sin(ω/2))|.

## Answers

1. **Which operation changed the signal amplitude?** Amplitude scaling (`scaled = 2*measured`). Every sample doubled: the peak went from 1.759 to 3.517. The frequency and the sample positions did not change, and the curve in `signal_operations.png` is just stretched vertically.
2. **How did the five-sample delay change the signal?** I added 5 zeros in front: `delayed = [zeros(1,5) measured]`. The whole signal moved 5 samples to the **right**, i.e. later in time. Its shape is unchanged: the script checks that `delayed(6:end)` equals `measured` exactly. It also became 5 samples longer (106). In a real system, a delay comes from things like processing time, buffering, or the time a signal takes to travel along a cable or through the air.
3. **What does h[n] represent?** The impulse response: the output the filter gives when the input is a single impulse δ[n]. For `h5 = ones(1,5)/5`, it is five samples of 0.2. It describes the filter completely, because any input is a sum of shifted, scaled impulses.
4. **How did convolution change the noisy signal?** Each output sample became the average of 5 neighbouring input samples. Random noise partly cancels in the average, but the slowly varying sine does not. So the red curve in `noise_filtering.png` is much smoother and close to the clean sine. The RMS error fell from 0.401 to 0.183.
5. **Differences between the 5-point and 15-point filters?** The 15-point output is the smoothest, with almost no small wiggles. However, its sine is only about 0.3 high instead of 1, and it no longer follows the clean signal. The 5-point output keeps about 90 % of the amplitude.
6. **Which filter removed more noise?** The 15-point filter removed more of the random variation, because averaging 15 samples reduces noise more than averaging 5. But it also removed most of the signal.
7. **Did the longer filter remove or distort useful information?** Yes. The sine has a period of 20 samples, so a 15-sample window averages most of one cycle and cancels the sine itself. Only 30.1 % of the amplitude remains, as predicted by the theoretical gain and measured on the clean sine. Its RMS error (0.507) is even larger than that of the unfiltered noisy signal (0.401).
8. **Which filter would you recommend?** The **5-point filter**. It has the lowest error against the clean signal (0.183), removes most of the noise, and keeps 90 % of the amplitude with the correct shape. The filter length should stay well below the signal period, here 20 samples.
9. **Real engineering application:** smoothing temperature or pressure sensor readings in an IoT device before they are displayed or used for an alarm threshold. The same idea also gives a simple trend line in measured data.

## AI Usage

Tool used: Claude

How I used it: to complete the TODO lines in the starter code, add the error and gain calculations, and help structure the answers.

What I verified or changed: I ran the script in MATLAB. I checked that the measured amplitudes of the filtered clean sine (0.904 and 0.301) match the formula for the moving-average gain, and that the delayed signal is the same signal shifted by 5 samples. I compared every answer with the figures. I added the extra `signal_delay.png` figure so the delay can be seen.
