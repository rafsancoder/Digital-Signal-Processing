# Digital Signal Processing – Course Assignments

MATLAB solutions and reports for the Digital Signal Processing course (IoT engineering).

## Objectives

- Implement each assignment as a clear, commented MATLAB script that an undergraduate can explain line by line.
- Check numerical results against theory inside the scripts (printed checks, CSV tables).
- Document each assignment with theory, equations, results and discussion.

## Software requirements

| Software | Needed for |
|---|---|
| MATLAB R2020a or newer (developed for R2025a) | all scripts (`exportgraphics`, `tiledlayout`, `xline`) |
| Image Processing Toolbox | image-processing labs (not yet implemented) |
| Python 3.10 + `requirements.txt` in each Python folder | Lab 11, AudioAI |
| Deep Learning Toolbox | Lecture 10 and 12 (not yet implemented) |

Lectures 01–04 use base MATLAB, except the Lecture 02 in-class script, which needs the Signal Processing Toolbox (`periodogram`).

## How to run

1. Clone the repository:
   ```powershell
   git clone https://github.com/rafsancoder/Digital-Signal-Processing.git
   ```
2. Open MATLAB and run the script in the assignment folder, for example `Lecture03/lecture03_convolution.m`.
3. Each script saves its figures next to the script, with the file names the assignment asks for. Paths are built with `fullfile`, so they work on Windows, macOS and Linux and do not depend on MATLAB's current folder.

## Assignments

| Assignment | Topic | Status |
|---|---|---|
| [Lecture 01](Lecture01/) | Sine waves: frequency, amplitude, noise | **Tested** in MATLAB R2026b |
| [Lecture 02](Lecture02/) | Sampling a 10 Hz sine, Nyquist, aliasing | **Tested** in MATLAB R2026b |
| [Lecture 02 – In-class](Lecture02_InClass/) | 7 kHz tone downsampled to 24/16/12/8 kHz | **Tested** in MATLAB R2026b |
| [Lecture 03](Lecture03/) | Convolution, moving-average filters | **Tested** in MATLAB R2026b |
| [Lecture 04](Lecture04/) | Z-transform, delay, FIR filter | **Tested** in MATLAB R2026b |
| [Lab 11 – Studded Tire Checkpoint](Lab11/) | Classical image processing vs YOLO, robustness study (Python) | **Tested** – notebook executed, real results |
| [Audio Analysis and AI](AudioAI/) | Option C: dog bark, spectrograms 512 vs 2048 (Python) | **Tested** – notebook executed, real results |
| [Lecture 05 – Fourier](https://github.com/rafsancoder/lecture-5-fourier-assignment) | Fourier series, FFT, leakage, DTFT vs DFT (separate repo, as the teacher requires) | **Tested** in MATLAB R2026b |
| [Lecture 06](Lecture06/) | FIR vs IIR low-pass on sensor data, 50 Hz hum notch on audio (report in README) | **Tested** in MATLAB R2026b |
| [Lecture 06 – In-class](Lecture06_InClass/) | Low-pass 3.4 kHz on noisy speech WAV, SNR 0.0 → 4.0 dB | **Tested** in MATLAB R2026b |
| [Lab 1](Lab01/) – [Lab 5](Lab05/) | Image as 2D signal, 2D convolution, fft2 filtering, noise filtering, edges and Otsu (teacher code + figures + reflections) | **Tested** in MATLAB R2026b |
| [In-class exercises](exercises/) | 6 image exercises (quantization, noise, contrast, filters/PSNR, edges, coin segmentation): executed Live Script + PDF | **Tested** in MATLAB R2026b |
| Other Moodle labs and assignments | Image processing, Fourier, filtering | Pending – see tracker |

MATLAB scripts were run in MATLAB Online (R2026b); the figures in each folder are the real output. The detailed status and the analysis of every assignment are in [ASSIGNMENT_TRACKER.md](ASSIGNMENT_TRACKER.md).

## Source attribution

- Assignment requirements come from the official course pages on Savonia Moodle (DSP 2026). Lab 11 uses the teacher-provided starter notebook, dataset and model; the dataset and model are not redistributed here.
- The Lecture 01–04 drafts were first planned from the public repository [eurusfox-24/Digital-Signal-Processing-CourseRepo](https://github.com/eurusfox-24/Digital-Signal-Processing-CourseRepo). That repository has no license, so no code, figures or images were copied from it. All code here was written independently.
- Theory follows A. V. Oppenheim and R. W. Schafer, *Discrete-Time Signal Processing*, 3rd ed., and the MathWorks MATLAB documentation.
- Code and documentation were drafted with the help of Claude (Anthropic). See the "AI assistance" section in each assignment.
