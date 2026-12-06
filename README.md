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

Lectures 01–04 use **base MATLAB only**.

## How to run

1. Clone the repository:
   ```powershell
   git clone https://github.com/rafsancoder/Digital-Signal-Processing.git
   ```
2. Open MATLAB and run the script in the assignment folder, for example `Lecture03/lecture03_convolution.m`.
3. Each script saves its figures and tables to a `results/` folder next to the script. Paths are built with `fullfile`, so they work on Windows, macOS and Linux and do not depend on MATLAB's current folder.

## Assignments

| Assignment | Topic | Status |
|---|---|---|
| [Lecture 01](Lecture01/) | Sine waves: frequency, amplitude, noise | Implemented, not tested |
| [Lecture 02 – Assignment](Lecture02/Assignment/) | Sampling a 10 Hz sine, Nyquist, aliasing | Implemented, not tested |
| [Lecture 02 – In-class](Lecture02/InClass_Audio_Sampling/) | Sampling a 7 kHz tone, FFT spectra | Implemented, not tested |
| [Lecture 03](Lecture03/) | Convolution, moving-average filters | Implemented, not tested |
| [Lecture 04](Lecture04/) | Z-transform, delay, FIR filter | Implemented, not tested |
| [Lab 11 – Studded Tire Checkpoint](Lab11/) | Classical image processing vs YOLO, robustness study (Python) | **Tested** – notebook executed, real results |
| [Audio Analysis and AI](AudioAI/) | Option C: dog bark, spectrograms 512 vs 2048 (Python) | **Tested** – notebook executed, real results |
| Other Moodle labs and assignments | Image processing, Fourier, filtering | Pending – see tracker |

"Not tested" means the script has not yet been run in MATLAB. The detailed status and the analysis of every assignment are in [ASSIGNMENT_TRACKER.md](ASSIGNMENT_TRACKER.md).

## Source attribution

- Assignment requirements come from the official course pages on Savonia Moodle (DSP 2026). Lab 11 uses the teacher-provided starter notebook, dataset and model; the dataset and model are not redistributed here.
- The Lecture 01–04 drafts were first planned from the public repository [eurusfox-24/Digital-Signal-Processing-CourseRepo](https://github.com/eurusfox-24/Digital-Signal-Processing-CourseRepo). That repository has no license, so no code, figures or images were copied from it. All code here was written independently.
- Theory follows A. V. Oppenheim and R. W. Schafer, *Discrete-Time Signal Processing*, 3rd ed., and the MathWorks MATLAB documentation.
- Code and documentation were drafted with the help of Claude (Anthropic). See the "AI assistance" section in each assignment.
