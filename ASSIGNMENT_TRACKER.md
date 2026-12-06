# DSP Course – Assignment Tracker

Course: *Digital Signal Processing, Torunoglu, 2026* (Savonia Moodle, course id 8479).
Requirements below come from the **official Moodle assignment pages** (read 2026-12-06). As of that date, every assignment showed **"No submissions have been made yet"**.

Status legend: Pending · In progress · Implemented · Tested · Completed · Blocked

## Course rules that apply to every assignment

- **AI is allowed, including Claude.** Verification is mandatory. Each README needs an **AI Usage** section in the format the assignment asks for. You must be able to explain every line orally.
- Most assignments are submitted as a **GitHub URL on Moodle**, with no PDF. The Z-Transform problem set is the exception.
- The repository must be **accessible to the lecturer**. It is public.

## Environment blockers

| Blocker | Affects |
|---|---|
| Local MATLAB R2025a install is incomplete. **Workaround:** MATLAB Online (R2026b) on the student account has Signal Processing, Image Processing, Deep Learning and Computer Vision toolboxes | Resolved for running scripts |
| Signal Processing Toolbox needed (`periodogram`, `fir1`, `butter`, `freqz`, `filtfilt`) | L02 in-class starter code, L06 filtering |
| Image Processing Toolbox needed | Labs 1–10, In-class exercises, Individual Image assignment |
| Deep Learning Toolbox + pretrained models (DnCNN, SqueezeNet, SID) | Labs 7, 8, 10 |
| MATLAB Live Script (`.mlx`) + PDF export required | In-class exercises, Individual Image assignment |

## Tracker

| # | Moodle assignment | Type | Needs | Repo folder | Status |
|---|---|---|---|---|---|
| 1 | Assignment 01 — Signal Visualization | MATLAB | base | `Lecture01/` | **Tested** (MATLAB Online R2026b, 2026-12-06) |
| 2 | Lecture 02 — Sampling and Aliasing | MATLAB | base | `Lecture02/` | **Tested** (MATLAB Online R2026b, 2026-12-06) |
| 3 | Lecture 02 In-class — Hearing and Seeing Aliasing | MATLAB | Signal Proc. TB (`periodogram`) | `Lecture02_InClass/` | **Tested** (MATLAB Online R2026b). Student should confirm the listening answer with `PLAY_AUDIO = true` |
| 4 | Lecture 03 — Signal Operations and Convolution | MATLAB | base | `Lecture03/` | **Tested** (MATLAB Online R2026b, 2026-12-06) |
| 5 | MATLAB Assignment on Z Transform and Sample Delays | MATLAB | base | `Lecture04/` | **Tested** (MATLAB Online R2026b, 2026-12-06), README has screenshots |
| 6 | Z-Transform Problem Assignment (10 problems) | **Hand-written PDF to Moodle** | – | – | **Student only.** Solve by hand, scan, upload `Firstname_Lastname_ZTransform.pdf` |
| 7 | Lecture 5 — Fourier (Series, DTFT, DFT), 4 exercises | MATLAB | base | separate repo [rafsancoder/lecture-5-fourier-assignment](https://github.com/rafsancoder/lecture-5-fourier-assignment) | **Tested** (MATLAB Online R2026b, 2026-12-06), d = 2. Submit that repo's URL on Moodle |
| 8 | Lecture 6 — Practical Digital Filtering (FIR vs IIR, 50 Hz hum) | MATLAB + 3–5 page report | Signal Proc. TB | `Lecture06/` | **Tested** (MATLAB Online R2026b, 2026-12-06). Report = `Lecture06/README.md`. Student to add listening note |
| 9 | Lecture 6 In-class — Inspect and filter a WAV file | MATLAB | Signal Proc. TB (or base) | `Lecture06_InClass/` | **Tested** (MATLAB Online R2026b, 2026-12-06), course file `06_speech_noise_0dB.wav`. Student to add listening note |
| 10 | MATLAB Signal Processing Onramp | MathWorks online course | – | – | **Student only** (take the course yourself, submit certificate) |
| 11 | Image Processing Onramp | MathWorks online course | – | `certificates/` | **Student only** (upload your own certificate) |
| 12 | Lab 1 — Image as 2D Signal | MATLAB (teacher code + screenshots + reflections) | Image Proc. TB | `Lab01/` | **Tested** (MATLAB Online R2026b, 2026-12-06), figures + explanations in README |
| 13 | Lab 2 — 2D Convolution & FIR Filters | MATLAB | Image Proc. TB | `Lab02/` | **Tested** (MATLAB Online R2026b, 2026-12-06), figures + explanations in README |
| 14 | Lab 3 — Frequency-Domain Filtering (fft2) | MATLAB | Image Proc. TB | `Lab03/` | **Tested** (MATLAB Online R2026b, 2026-12-06), figures + explanations in README |
| 15 | Lab 4 — Noise and Filtering | MATLAB | Image Proc. TB | `Lab04/` | **Tested** (MATLAB Online R2026b, 2026-12-06), figures + explanations in README |
| 16 | Lab 5 — Edge Detection and Segmentation | MATLAB | Image Proc. TB | `Lab05/` | **Tested** (MATLAB Online R2026b, 2026-12-06), figures + explanations in README |
| 17 | Lab 6 — Mini Project: Integrated Pipeline | MATLAB | Image Proc. TB + **your own image** | `Lab06/` | Blocked (own image) |
| 18 | Lab 7 — Traditional vs AI (Wiener vs DnCNN) | MATLAB | Image Proc. + Deep Learning TB | `Lab07/` | Pending |
| 19 | Lab 8 — Hybrid K-means + SqueezeNet | MATLAB | Image Proc. + Deep Learning TB + SqueezeNet | `Lab08/` | Pending |
| 20 | Lab 9 — Tire stud detector without AI | MATLAB | Image Proc. TB + 2 teacher images on Moodle | `Lab09/` | Pending (images to download) |
| 21 | Lab 10 — Low-light enhancement (SID model) | MATLAB | Image Proc. + Deep Learning TB, `Example_03.png` on Moodle | `Lab10/` | Pending |
| 22 | Individual Assignment — Audio Analysis and AI (choose A/B/C) | **Python notebook** | Python, lecture notebook + audio ZIP from Moodle | `AudioAI/` | **Tested** (Option C, executed 2026-12-06). Student must add own listening note in notebook section 5 |
| 23 | Individual Assignment — Image Processing Fundamentals (choose A/B/C) | MATLAB Live Script + PDF | Image Proc. TB | `ImageFundamentals/` | Pending |
| 24 | In-class exercises (6 exercises) | MATLAB Live Script + PDF | Image Proc. TB | `exercises/` | **Tested** (MATLAB Online R2026b, 2026-12-06): executed `exercises.mlx` + `exercises.pdf` |
| 25 | LAB 11 — Studded Tire Checkpoint (classical vs YOLO, final project) | **Python notebook** | Python, OpenCV, scikit-image, scikit-learn, Ultralytics | `Lab11/` | **Tested** (executed end-to-end 2026-12-06; all self-checks PASS). Optional bonus not attempted |
| 26 | Project GitHub Link Submission | Moodle link | – | – | **Due within ~9 h of 2026-12-06 (≈ 23:00 local)**. Student submits the link |

Quizzes and final exams (Practice Quiz, Final Exam A/B) are for the student only and are not covered here.

## Notes on Lecture 01–04

Reworked on 2026-12-06 to the official file names, folder layout and README formats, then run in MATLAB Online. Figures in each folder are the real output of that run.
