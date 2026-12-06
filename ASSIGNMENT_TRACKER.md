# DSP Course – Assignment Tracker

Course: *Digital Signal Processing, Torunoglu, 2026* (Savonia Moodle, course id 8479).
Requirements below come from the **official Moodle assignment pages** (read 2026-12-06). As of that date, every assignment showed **"No submissions have been made yet"**.

Status legend: Pending · In progress · Implemented · Tested · Completed · Blocked

## Course rules that apply to every assignment

- **AI is allowed, including Claude.** Verification is mandatory. Each README needs an **AI Usage** section in the format the assignment asks for. You must be able to explain every line orally.
- Most assignments are submitted as a **GitHub URL on Moodle**, with no PDF. The Z-Transform problem set is the exception.
- The repository must be **accessible to the lecturer**. It is currently private, so add the lecturer as a collaborator or make it public before submitting.

## Environment blockers

| Blocker | Affects |
|---|---|
| MATLAB R2025a install is incomplete (no `MATLAB.exe`, no toolboxes) | Every MATLAB assignment: none can be Tested |
| Signal Processing Toolbox needed (`periodogram`, `fir1`, `butter`, `freqz`, `filtfilt`) | L02 in-class starter code, L06 filtering |
| Image Processing Toolbox needed | Labs 1–10, In-class exercises, Individual Image assignment |
| Deep Learning Toolbox + pretrained models (DnCNN, SqueezeNet, SID) | Labs 7, 8, 10 |
| MATLAB Live Script (`.mlx`) + PDF export required | In-class exercises, Individual Image assignment |

## Tracker

| # | Moodle assignment | Type | Needs | Repo folder | Status |
|---|---|---|---|---|---|
| 1 | Assignment 01 — Signal Visualization | MATLAB | base | `Lecture01/` | Implemented, not tested. **Rework:** script name `Lecture01_signal_visualization.m`, PNGs in folder root, AI-usage format |
| 2 | Lecture 02 — Sampling and Aliasing | MATLAB | base | `Lecture02/` | Implemented, not tested. **Rework:** required structure is `Lecture02/` (not `Lecture02/Assignment/`), PNGs in root, README sections fixed by teacher |
| 3 | Lecture 02 In-class — Hearing and Seeing Aliasing | MATLAB | Signal Proc. TB (`periodogram`) | `Lecture02_InClass/` | Implemented, not tested. **Rework:** teacher's starter downsamples a 48 kHz signal with `x(1:M:end)`; follow that |
| 4 | Lecture 03 — Signal Operations and Convolution | MATLAB | base | `Lecture03/` | Implemented, not tested. **Rework:** script `Lecture03_convolution.m`, PNGs in root, teacher's AI-usage format |
| 5 | MATLAB Assignment on Z Transform and Sample Delays | MATLAB | base | `Lecture04/` | Implemented, not tested. README needs plot screenshots |
| 6 | Z-Transform Problem Assignment (10 problems) | **Hand-written PDF to Moodle** | – | – | **Student only.** Solve by hand, scan, upload `Firstname_Lastname_ZTransform.pdf` |
| 7 | Lecture 5 — Fourier (Series, DTFT, DFT), 4 exercises | MATLAB | base | teacher asks for repo **`lecture-5-fourier-assignment`** | Pending. Exercise 3 needs **d = last digit of student number** |
| 8 | Lecture 6 — Practical Digital Filtering (FIR vs IIR, 50 Hz hum) | MATLAB + 3–5 page report | Signal Proc. TB | `Lecture06/` | Pending |
| 9 | Lecture 6 In-class — Inspect and filter a WAV file | MATLAB | Signal Proc. TB (or base) | `Lecture06_InClass/` | Pending. Needs a WAV file (teacher's or own recording) |
| 10 | MATLAB Signal Processing Onramp | MathWorks online course | – | – | **Student only** (take the course yourself, submit certificate) |
| 11 | Image Processing Onramp | MathWorks online course | – | `certificates/` | **Student only** (upload your own certificate) |
| 12 | Lab 1 — Image as 2D Signal | MATLAB (teacher code + screenshots + reflections) | Image Proc. TB | `Lab01/` | Pending |
| 13 | Lab 2 — 2D Convolution & FIR Filters | MATLAB | Image Proc. TB | `Lab02/` | Pending |
| 14 | Lab 3 — Frequency-Domain Filtering (fft2) | MATLAB | Image Proc. TB | `Lab03/` | Pending |
| 15 | Lab 4 — Noise and Filtering | MATLAB | Image Proc. TB | `Lab04/` | Pending |
| 16 | Lab 5 — Edge Detection and Segmentation | MATLAB | Image Proc. TB | `Lab05/` | Pending |
| 17 | Lab 6 — Mini Project: Integrated Pipeline | MATLAB | Image Proc. TB + **your own image** | `Lab06/` | Blocked (own image) |
| 18 | Lab 7 — Traditional vs AI (Wiener vs DnCNN) | MATLAB | Image Proc. + Deep Learning TB | `Lab07/` | Pending |
| 19 | Lab 8 — Hybrid K-means + SqueezeNet | MATLAB | Image Proc. + Deep Learning TB + SqueezeNet | `Lab08/` | Pending |
| 20 | Lab 9 — Tire stud detector without AI | MATLAB | Image Proc. TB + 2 teacher images on Moodle | `Lab09/` | Pending (images to download) |
| 21 | Lab 10 — Low-light enhancement (SID model) | MATLAB | Image Proc. + Deep Learning TB, `Example_03.png` on Moodle | `Lab10/` | Pending |
| 22 | Individual Assignment — Audio Analysis and AI (choose A/B/C) | **Python notebook** | Python, lecture notebook + audio ZIP from Moodle | `AudioAI/` | **Tested** (Option C, executed 2026-12-06). Student must add own listening note in notebook section 5 |
| 23 | Individual Assignment — Image Processing Fundamentals (choose A/B/C) | MATLAB Live Script + PDF | Image Proc. TB | `ImageFundamentals/` | Pending |
| 24 | In-class exercises (6 exercises) | MATLAB Live Script + PDF | Image Proc. TB | `exercises/` | Pending |
| 25 | LAB 11 — Studded Tire Checkpoint (classical vs YOLO, final project) | **Python notebook** | Python, OpenCV, scikit-image, scikit-learn, Ultralytics | `Lab11/` | **Tested** (executed end-to-end 2026-12-06; all self-checks PASS). Optional bonus not attempted |
| 26 | Project GitHub Link Submission | Moodle link | – | – | **Due within ~9 h of 2026-12-06 (≈ 23:00 local)**. Student submits the link |

Quizzes and final exams (Practice Quiz, Final Exam A/B) are for the student only and are not covered here.

## Notes on the existing Lecture 01–04 work

The scripts are mathematically correct (checked with NumPy). However, they were written before the official instructions were available, and they differ from them in file names, folder layout and README format. They will be reworked to match the teacher's required structure. The analysis findings stay valid, for example the Lecture 03 result that the 15-point filter removes ~70 % of the wanted sine.
