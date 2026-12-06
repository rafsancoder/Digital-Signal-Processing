### Memo to the City Council – Studded Tire Checkpoint Pilot

**Recommendation.** Use the **YOLO11n-cls model**, combined with classical restoration for motion blur and CLAHE for low light. Do **not** use it to issue fines automatically yet.

- **YOLO vs the classical pipeline:** on the 74 test images, YOLO reached **90.5 % accuracy** (95 % bootstrap CI 83.8–96.0 %, F1 0.914). The classical HOG + blob + SVM pipeline reached **68.9 %** (CI 58.1–79.7 %). The gap of 21.6 percentage points is statistically meaningful.
- **Hybrid steps:** classical processing helps the deep model in specific cases.
  - Wiener deconvolution with the correct blur kernel raised YOLO accuracy on blurred images (L = 15 px) from 70.3 % to 86.5 %.
  - CLAHE raised accuracy on strongly darkened images (γ = 2.5, noise σ = 15) from 77.0 % to 87.8 %.
  - On clean images, CLAHE made no meaningful difference.

**Which error is worse.** A false positive fines an innocent driver, so I consider it the worse error. A false negative only lets one studded tire pass a single checkpoint.
- **Test result:** at the default threshold of 0.5, YOLO made **7 false positives out of 37 non-studded tires** (precision 84.1 %) and **no false negatives**.
- **Validation:** on the validation set the same threshold gave no false positives at all, and the precision-target rule chose 0.48.
- **The threshold does not transfer:** validation was clearly easier than test (98.7 % vs 90.5 % accuracy), partly because of near-duplicate images between splits. The most confident wrong test prediction had 0.97 confidence.
- **Consequence:** no threshold chosen on validation can guarantee "no innocent driver fined". Positive detections should go to a **human reviewer** as evidence. A high threshold (for example 0.95, which kept 100 % precision and 76 % recall on validation) can be used to choose which cases are shown first.

**Where the system stops being reliable.**
- **Motion blur:** accuracy stays at about 90 % for 5 px blur. It falls to 70 % at 15 px, 60 % at 25 px and 57 % at 35 px. With Wiener restoration (known kernel), the 15 px case recovers to 86.5 %, but 35 px still gives only 66 %.
- **Lighting:** mild darkening (γ = 1.5, σ = 5) is tolerated (86.5 %).
- **Night-time combined case:** blur 15 px, γ = 2.0 and σ = 10 together give **58–66 %** whatever preprocessing is used. The lower confidence limits are 47–55 %, close to guessing. The system should not be trusted at night without better lighting or a shorter exposure.
- **Kernel assumption:** restoration only helps when the blur length is known. With a wrong assumed kernel (9 or 21 instead of 15), the Wiener filter creates strong ringing artefacts.

**Speed.** YOLO11n-cls needed **about 7–8 ms per image** on a laptop CPU (8.2 ms in the final run). This was measured locally, not on the Colab CPU the assignment names. A small edge computer would be several times slower, but even 50 ms per image is fast enough for one photo per passing car. **Running at the roadside is feasible.** The classical pipeline is faster (4.8 ms) but far less accurate.

**Data to collect next.**
1. Images from the **actual camera position**: side view, moving cars, day and night. Record the vehicle speed and exposure time, so the blur length is known for Wiener restoration.
2. Many more **non-studded winter tires photographed in the same real-world style** as the studded ones. All of YOLO's errors were real-world photos of non-studded winter tires, so the model partly relies on photo style rather than on studs.
3. A **de-duplicated** train/validation/test split and a larger test set, so that confidence intervals become narrow enough to set a fine-issuing threshold responsibly.
