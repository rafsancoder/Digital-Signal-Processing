"""Build analysis.ipynb for the Audio Analysis assignment (Option C).

Run from this folder:  python build_notebook.py
Then execute:          jupyter nbconvert --to notebook --execute --inplace analysis.ipynb
"""
import json
from pathlib import Path

import nbformat as nbf

HERE = Path(__file__).parent
TEXT = json.loads((HERE / "notebook_text.json").read_text(encoding="utf-8")) \
    if (HERE / "notebook_text.json").exists() else {}


def md(s):
    return nbf.v4.new_markdown_cell(s.strip())


def code(s):
    return nbf.v4.new_code_cell(s.strip())


cells = [
    md("""
# Audio Analysis and AI — Option C: Analyse an environmental sound

**Question.** Where in time and frequency is the energy of one dog bark, and how does the
STFT window length (512 vs 2048 samples) change what the spectrogram shows?

**Data.** `data/classification/1-100032-A-0.wav` from the course package
(`Audio_Course_Student_Package.zip`, class `dog`, training split).
ESC-50 clip derived from *rose_bark.wav* by **nfrae** on Freesound
(https://freesound.org/people/nfrae/sounds/100032/), licence **CC0**.
The original file is 44.1 kHz mono, 5.0 s. It is resampled to **16 kHz** for the analysis.

**Settings.** FS = 16 000 Hz, hop = 160 samples (10 ms) for both spectrograms,
Hann window, window lengths 512 samples (32 ms) and 2048 samples (128 ms).
"""),
    code("""
import os
from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import librosa, librosa.display
import soundfile as sf
from IPython.display import Audio, display

FS = 16000
HOP = 160
WINDOWS = [512, 2048]
FILE = 'classification/1-100032-A-0.wav'

# Folder that holds the unzipped course package (contains data/manifest.csv).
ROOT = Path(os.environ.get('AUDIO_COURSE_ROOT', '../../audio-materials/pkg'))
DATA = ROOT / 'data'
OUT = Path('results'); OUT.mkdir(exist_ok=True)
assert (DATA / 'manifest.csv').exists(), 'Set AUDIO_COURSE_ROOT to the unzipped course package.'

manifest = pd.read_csv(DATA / 'manifest.csv')
row = manifest[manifest.file == FILE].iloc[0]
print(row[['file', 'label', 'group', 'split']].to_dict())
"""),
    code("""
# Same loader as the lecture notebook: mono, float32, resampled to 16 kHz.
def load_audio(path, target_rate=FS):
    x, rate = sf.read(str(path), dtype='float32', always_2d=True)
    x = x.mean(axis=1)
    assert len(x) > 0 and np.isfinite(x).all(), 'Invalid audio.'
    if rate != target_rate:
        x = librosa.resample(x, orig_sr=rate, target_sr=target_rate)
    return np.asarray(x, dtype=np.float32), rate

x, original_rate = load_audio(DATA / FILE)
t = np.arange(len(x)) / FS
print(f'Original rate: {original_rate} Hz, analysed at {FS} Hz')
print(f'Duration: {len(x)/FS:.2f} s, samples: {len(x)}, peak |x|: {np.abs(x).max():.3f}')
display(Audio(x, rate=FS, normalize=False))
"""),
    md("""
## 1. Waveform and frequency spectrum

The spectrum below is taken over the whole clip with a Hann window, so it averages the bark
and the quiet parts together. A second spectrum is taken over the bark interval only
(found in section 3).
"""),
    code("""
def spectrum(a, fs=FS):
    a = np.asarray(a, dtype=float); a = a - a.mean()
    s = np.abs(np.fft.rfft(a * np.hanning(len(a))))
    return np.fft.rfftfreq(len(a), 1/fs), 20*np.log10(np.maximum(s / max(s.max(), 1e-12), 1e-6))

f_all, d_all = spectrum(x)
fig, ax = plt.subplots(2, 1, figsize=(10, 6))
ax[0].plot(t, x, lw=.6)
ax[0].set(title='Waveform: 1-100032-A-0.wav (dog)', xlabel='Time (s)', ylabel='Amplitude', xlim=(0, t[-1]))
ax[1].plot(f_all, d_all, lw=.7)
ax[1].set(title='Spectrum of the whole clip (Hann window)', xlabel='Frequency (Hz)',
          ylabel='Relative dB', xlim=(0, FS/2), ylim=(-90, 3))
ax[1].grid(alpha=.3)
plt.tight_layout(); plt.savefig(OUT/'01_waveform_spectrum.png', dpi=140); plt.show()
"""),
    md("""
## 2. Spectrograms: 512 vs 2048 samples, hop 160

Both use the same signal, hop length and dB reference (the largest magnitude of either
spectrogram), so the colours are directly comparable. Magnitudes are divided by the window sum
so that a sine has the same height for both window lengths.
"""),
    code("""
specs = {}
for n in WINDOWS:
    S = np.abs(librosa.stft(x, n_fft=n, hop_length=HOP, window='hann', center=True))
    specs[n] = S / np.hanning(n).sum()
ref = max(S.max() for S in specs.values())

fig, axes = plt.subplots(2, 1, figsize=(11, 7), sharex=True)
for ax, n in zip(axes, WINDOWS):
    db = librosa.amplitude_to_db(specs[n], ref=ref)
    im = librosa.display.specshow(db, sr=FS, hop_length=HOP, n_fft=n, x_axis='time', y_axis='linear',
                                  ax=ax, vmin=-80, vmax=0, cmap='magma')
    ax.set(title=f'Window {n} samples ({1000*n/FS:.0f} ms), hop {HOP} samples ({1000*HOP/FS:.0f} ms), '
                 f'bin spacing {FS/n:.1f} Hz', ylabel='Frequency (Hz)')
fig.colorbar(im, ax=axes, label='dB relative to the largest magnitude')
plt.savefig(OUT/'02_spectrograms_512_vs_2048.png', dpi=140, bbox_inches='tight'); plt.show()
"""),
    md("""
## 3. A relevant time interval and frequency region

The bark interval is found from the short-time RMS energy (512-sample frames, hop 160):
frames above 10 % of the maximum RMS. The frequency region is where 10 %–90 % of the power of
those frames lies, measured on the 2048-sample spectrogram.
"""),
    code("""
rms = librosa.feature.rms(y=x, frame_length=512, hop_length=HOP, center=True)[0]
tr = librosa.frames_to_time(np.arange(len(rms)), sr=FS, hop_length=HOP)
active = rms > 0.1 * rms.max()
t_start, t_end = tr[active].min(), tr[active].max()
print(f'Bark interval (RMS > 10 % of max): {t_start:.2f} s to {t_end:.2f} s '
      f'({1000*(t_end-t_start):.0f} ms), {active.sum()} frames')

P = specs[2048]**2
fr = librosa.fft_frequencies(sr=FS, n_fft=2048)
ts = librosa.frames_to_time(np.arange(P.shape[1]), sr=FS, hop_length=HOP)
band = P[:, (ts >= t_start) & (ts <= t_end)].mean(axis=1)
cum = np.cumsum(band) / band.sum()
f10, f50, f90 = fr[np.searchsorted(cum, [.1, .5, .9])]
f_peak = fr[np.argmax(band)]
print(f'Power 10-90 % between {f10:.0f} Hz and {f90:.0f} Hz, median {f50:.0f} Hz, strongest bin {f_peak:.0f} Hz')

# Spectrum of the bark interval only, compared with the whole clip.
seg = x[int(t_start*FS):int(t_end*FS)+1]
f_seg, d_seg = spectrum(seg)
fig, ax = plt.subplots(2, 1, figsize=(10, 6))
ax[0].plot(tr, rms, lw=.8); ax[0].axhline(.1*rms.max(), ls='--', c='gray', label='10 % of max')
ax[0].axvspan(t_start, t_end, color='orange', alpha=.3, label='bark interval')
ax[0].set(title='Short-time RMS (512-sample frames, hop 160)', xlabel='Time (s)', ylabel='RMS', xlim=(0, tr[-1]))
ax[0].legend()
ax[1].plot(f_all, d_all, lw=.6, alpha=.6, label='whole clip')
ax[1].plot(f_seg, d_seg, lw=.8, label='bark interval only')
ax[1].axvspan(f10, f90, color='orange', alpha=.2, label='10-90 % power')
ax[1].set(xlabel='Frequency (Hz)', ylabel='Relative dB', xlim=(0, FS/2), ylim=(-90, 3)); ax[1].legend(); ax[1].grid(alpha=.3)
plt.tight_layout(); plt.savefig(OUT/'03_bark_interval.png', dpi=140); plt.show()
display(Audio(seg, rate=FS, normalize=False))
"""),
    md("""
## 4. Zoom on the bark: what the window length changes

Same time range and frequency range for both windows, with the bark interval marked.
"""),
    code("""
pad = 0.15
fig, axes = plt.subplots(1, 2, figsize=(12, 4.5), sharey=True)
for ax, n in zip(axes, WINDOWS):
    db = librosa.amplitude_to_db(specs[n], ref=ref)
    librosa.display.specshow(db, sr=FS, hop_length=HOP, n_fft=n, x_axis='time', y_axis='linear',
                             ax=ax, vmin=-80, vmax=0, cmap='magma')
    for v in (t_start, t_end): ax.axvline(v, c='cyan', ls='--', lw=1)
    ax.set(xlim=(t_start-pad, t_end+pad), ylim=(0, 4000), title=f'Window {n} ({1000*n/FS:.0f} ms)')
plt.tight_layout(); plt.savefig(OUT/'04_zoom_bark.png', dpi=140); plt.show()

# Numbers behind the comparison: time spread of the bark energy and sharpness of the strongest peak.
rows = []
for n in WINDOWS:
    Sp = specs[n]**2
    frames_t = librosa.frames_to_time(np.arange(Sp.shape[1]), sr=FS, hop_length=HOP)
    e = Sp.sum(axis=0); loud = e > 0.1*e.max()
    fbin = librosa.fft_frequencies(sr=FS, n_fft=n)
    m = Sp[:, (frames_t >= t_start) & (frames_t <= t_end)].mean(axis=1)
    k = np.argmax(m); half = m >= m[k]/2
    lo = k
    while lo > 0 and half[lo-1]: lo -= 1
    hi = k
    while hi < len(m)-1 and half[hi+1]: hi += 1
    rows.append({'window_samples': n, 'window_ms': 1000*n/FS, 'bin_spacing_Hz': FS/n,
                 'energy_above_10pct_duration_ms': 1000*(frames_t[loud].max()-frames_t[loud].min()),
                 'strongest_peak_Hz': fbin[k], 'peak_width_half_power_Hz': fbin[hi]-fbin[lo]+FS/n})
table = pd.DataFrame(rows).round(1)
table.to_csv(OUT/'window_comparison.csv', index=False)
display(table)
"""),
]

for key in ["discussion"]:
    if key in TEXT:
        cells.append(md(TEXT[key]))

nb = nbf.v4.new_notebook()
nb.cells = cells
nb.metadata["kernelspec"] = {"name": "python3", "display_name": "Python 3", "language": "python"}
nbf.write(nb, HERE / "analysis.ipynb")
print("wrote analysis.ipynb with", len(cells), "cells")
