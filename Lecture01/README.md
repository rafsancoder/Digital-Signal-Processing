# Assignment 01 — Signal Visualization with MATLAB

Script: [`Lecture01_signal_visualization.m`](Lecture01_signal_visualization.m). It runs from beginning to end in MATLAB R2026b (MATLAB Online) without errors and saves the PNGs next to itself.

Model of every signal: x(t) = A·sin(2πft), sampled densely (1000 points per second) so the plots look continuous.

## Task 1 — Sine wave (A = 1, f = 5 Hz, 1 s)

![Task 1](task1_sine_5Hz.png)

## Task 2 — Different frequencies (2, 5, 10 Hz)

![Frequency comparison](frequency_comparison.png)

- **Which signal changes fastest?** The 10 Hz signal. It completes 10 cycles in 1 s (period 0.1 s), against 5 cycles for 5 Hz and 2 cycles for 2 Hz. The script prints these cycle counts.
- **Which signal has the lowest frequency?** The 2 Hz signal (period 0.5 s).
- **How can you see the difference in the plots?** All three plots share the same time axis, so you can count the peaks in one second. More peaks, closer together, means a higher frequency. The height is the same in all three.

## Task 3 — Different amplitudes (0.5, 1, 2 at 5 Hz)

![Amplitude comparison](amplitude_comparison.png)

- **Which signal has the largest amplitude?** A = 2. The measured peaks are 0.500, 1.000 and 2.000 (printed by the script). All subplots use the same y-axis (−2.2…2.2), so the heights can be compared directly.
- **Does changing amplitude change frequency?** No. All three cross zero at the same times and have 5 peaks per second. Only the height changes.
- **Real-world example:** loudness in audio. A microphone signal with twice the amplitude is louder, but the pitch is the same. In a vibration sensor, a larger amplitude can mean a fault is getting worse.

## Task 4 — Clean vs noisy

![Clean vs noisy](clean_vs_noisy_signal.png)

Gaussian noise with standard deviation 0.3 was added (`rng(0)`, so the same noise on every run). The signal-to-noise ratio is 7.45 dB, both in theory (10·log10((1²/2)/0.3²)) and as measured.

- **What changed after adding noise?** The smooth curve became jagged. Each sample moves randomly up or down, and the peaks are no longer all exactly 1.
- **Can you still recognize the original signal?** Yes. The 5 Hz shape and the 5 peaks per second are still clearly visible, because the signal power is about 5.6 times the noise power.
- **Real-world source of noise:** thermal noise in electronic components, or electrical interference from power lines and motors picked up by sensor cables.

## Task 5 — Saved figures

`frequency_comparison.png`, `amplitude_comparison.png`, `clean_vs_noisy_signal.png` (plus `task1_sine_5Hz.png`).

## AI Usage

- **AI Tool Used:** Claude
- **Prompt:** "Write a MATLAB script for this assignment (sine waves of different frequency and amplitude, a noisy signal, save the PNG files) and explain how to check that the plots are correct."
- **What AI Suggested:** a script with one section per task, a dense time vector, `tiledlayout` subplots with the same y-limits for the amplitude comparison, a fixed random seed, and an SNR check against theory.
- **Did the code work immediately?** Yes, after one change. The first export from MATLAB Online produced dark-theme figures.
- **What did you modify?** I forced a light figure theme before saving and saved the PNGs in the `Lecture01` folder instead of a `results` subfolder.
- **How did you verify the result?** I ran the script in MATLAB. I checked that the printed cycle counts (2, 5, 10), the peak values (0.5, 1, 2) and the SNR (7.45 dB in theory and as measured) match the plots, and I counted the peaks in each figure.
