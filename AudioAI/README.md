# Individual Assignment — Audio Analysis and AI

**Selected option: C — Analyse an environmental sound.**

Question: where in time and frequency is the energy of one dog bark, and how does the STFT window length (512 vs 2048 samples) change what the spectrogram shows?

## Audio

| | |
|---|---|
| File | `data/classification/1-100032-A-0.wav` from the course package `Audio_Course_Student_Package.zip` |
| Class / split | `dog`, training split (group `freesound_100032`) |
| Format | 44.1 kHz mono, 5.0 s; resampled to 16 kHz for the analysis |
| Source | ESC-50 clip derived from *rose_bark.wav* by **nfrae**, Freesound https://freesound.org/people/nfrae/sounds/100032/, licence **CC0** |

The audio file itself is not stored in this repository. Only the figures made from it are stored here.

## Settings

| Setting | Value |
|---|---|
| Sample rate | 16 000 Hz |
| Hop length | 160 samples (10 ms), same for both spectrograms |
| Windows | Hann, 512 samples (32 ms) and 2048 samples (128 ms) |
| dB reference | the largest magnitude of either spectrogram, colour range −80…0 dB |
| Bark interval | frames with RMS > 10 % of maximum (512-sample frames, hop 160) |
| Frequency region | 10 %–90 % of the power in the bark interval (2048-sample spectrogram) |

## Files

| File | Content |
|---|---|
| `analysis.ipynb` | executed notebook with outputs and written explanations |
| `results/01_waveform_spectrum.png` | waveform and whole-clip spectrum |
| `results/02_spectrograms_512_vs_2048.png` | full spectrograms for both windows |
| `results/03_bark_interval.png` | RMS envelope with the bark interval, and the spectrum of that interval |
| `results/04_zoom_bark.png` | zoom on the bark, 0–4 kHz, both windows |
| `results/window_comparison.csv` | numbers behind the comparison |
| `build_notebook.py`, `notebook_text.json` | script that generates `analysis.ipynb` |

## How to run

1. Download `Audio_Course_Student_Package.zip` from Moodle and unzip it. The folder must contain `data/manifest.csv`.
2. Install the packages:
   ```powershell
   pip install -r requirements.txt
   ```
3. Tell the notebook where the package is, then run it from this folder:
   ```powershell
   $env:AUDIO_COURSE_ROOT = "C:\path\to\unzipped\package"
   ```
   ```powershell
   jupyter nbconvert --to notebook --execute --inplace analysis.ipynb
   ```
   If the variable is not set, the notebook looks in `../../audio-materials/pkg`.

Tested on Python 3.10 with librosa 0.11.0, soundfile 0.14.0, matplotlib 3.10.

## Results

| Window | Bin spacing | Loud part of bark (energy > 10 %) | Width of the 850 Hz peak (half power) |
|---|---|---|---|
| 512 (32 ms) | 31.2 Hz | 110 ms | ≈94 Hz |
| 2048 (128 ms) | 7.8 Hz | 140 ms | ≈16 Hz |

- **Time interval:** 2.26–2.44 s (≈180 ms). Outside about 2.24–2.57 s the file is digital silence.
- **Frequency region:** 80 % of the bark's power lies between ≈820 Hz and ≈2.3 kHz (median ≈1.6 kHz). The strongest component is at ≈850 Hz.

![Zoom on the bark](results/04_zoom_bark.png)

## Main conclusion

The STFT trades time resolution for frequency resolution.
- The 512-sample window shows the bark's sharp onset and short duration, but its frequency bands are wide and blurred.
- The 2048-sample window resolves the 850 Hz component and the bands around 1.1, 1.6 and 2.2 kHz as thin lines. However, it smears the bark in time: energy appears about 30 ms before the bark starts, and the loud part looks 30 ms longer.

For a short transient like a bark, the shorter window is better for locating the event. The longer window is better for identifying its frequencies.

## Limitation

This is one recording of one bark. The frequency region describes this clip, not dogs in general. The interval and band edges also depend on the thresholds I chose (10 % RMS, 10–90 % power). In addition, resampling to 16 kHz hides everything above 8 kHz.

## AI usage

- **Tool used:** Claude.
- **How I used it:** help writing the plotting and analysis code and drafting the explanation text.
- **What I verified:** I ran the notebook, checked that the numbers in the text match the printed outputs and `window_comparison.csv`, compared the figures with the explanations, and listened to the clip.
