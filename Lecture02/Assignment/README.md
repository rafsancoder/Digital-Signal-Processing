# Lecture 02 – Sampling and Aliasing

> **Status: Implemented, not yet tested.** The script has not been run in MATLAB yet because the local MATLAB installation is incomplete. The expected values below were checked independently with NumPy, but they are not MATLAB output.

## Objective

Sample a 10 Hz sine wave at 15, 20, 25, 50 and 100 Hz. Decide which rates satisfy the Nyquist criterion, show where aliasing occurs, and recommend a sampling rate for a simple condition-monitoring system.

*Requirements were reconstructed from course material; check them against the assignment sheet on Moodle.*

## Theory

Sampling at rate $f_s$ takes the values $x[n] = x(n/f_s)$.

**Nyquist criterion.** A signal whose highest frequency is $f_\text{max}$ can be reconstructed from its samples if

$$f_s > 2 f_\text{max}$$

For $f = 10$ Hz the Nyquist rate is 20 Hz. The inequality is **strict**: sampling at exactly $2f$ is not enough (see the 20 Hz result).

**Aliasing.** The sequences $\sin(2\pi f n/f_s)$ and $\sin(2\pi (f - k f_s) n/f_s)$ are identical for every integer $k$. Therefore the samples look like a sine at the apparent frequency

$$f_a = |f - k f_s|, \qquad k = \text{round}(f/f_s)$$

At $f_s = 15$ Hz: $f_a = |10 - 15| = 5$ Hz.

## Implementation

`lecture02_sampling_aliasing.m`

- A fine time grid (0.1 ms) represents the "analog" signal.
- One loop handles all five sampling rates. For each rate it computes:
  - whether the Nyquist criterion holds,
  - the number of samples per cycle,
  - the apparent frequency,
  - the largest sample value.
- When aliasing occurs, the alias sine is drawn as a dashed line. It passes exactly through every sample point, which shows why the samples cannot tell the two frequencies apart.
- Results are saved as one figure per rate, an overview figure and `results/sampling_summary.csv`.

## How to run

Run `lecture02_sampling_aliasing` in MATLAB. Base MATLAB only.

Output in `results/`: `original_signal.png`, `sampling_15Hz.png`, `sampling_20Hz.png`, `sampling_25Hz.png`, `sampling_50Hz.png`, `sampling_100Hz.png`, `sampling_overview.png`, `sampling_summary.csv`.

## Expected results (independent NumPy check, not MATLAB output)

| fs (Hz) | Nyquist satisfied? | Samples per cycle | Apparent frequency (Hz) | Largest \|sample\| |
|---|---|---|---|---|
| 15 | No | 1.5 | **5** | 0.866 |
| 20 | Boundary (fs = 2f) | 2.0 | – | **≈ 6·10⁻¹⁵ (all zero)** |
| 25 | Yes | 2.5 | 10 | 0.951 |
| 50 | Yes | 5.0 | 10 | 0.951 |
| 100 | Yes | 10.0 | 10 | 0.951 |

## Discussion

- **15 Hz:** below the Nyquist rate. The samples fit a 5 Hz sine exactly, so the 10 Hz signal is aliased to 5 Hz.
- **20 Hz:** exactly at the Nyquist rate. Every sample is $\sin(2\pi\cdot 10\cdot n/20) = \sin(\pi n) = 0$, so the sampled signal is a flat line and the sine is lost completely. With a different phase (for example a cosine) the samples would land on the peaks instead. At exactly $f_s = 2f$, the result depends on the phase, and this is why the criterion requires $f_s > 2f$.
- **25 Hz:** satisfies the criterion with 2.5 samples per cycle. In theory the signal can be reconstructed, but the samples alone look rough.
- **50 Hz:** 5 samples per cycle. The waveform shape is clear from the samples.
- **100 Hz:** 10 samples per cycle. Very close to the original, but twice the data of 50 Hz.

**Recommendation:** 50 Hz. It is 2.5 times the Nyquist rate. That gives a safety margin for small frequency changes and for an imperfect anti-aliasing filter, and it produces half the data of 100 Hz. In a real system the rate must be chosen from the highest frequency present in the sensor signal, including noise and harmonics, not only from the main 10 Hz component, and an analog anti-aliasing low-pass filter is needed before the ADC.

## Conclusion

The sampling rate must be strictly greater than twice the highest signal frequency. Below that limit, the signal appears at a false (alias) frequency. Exactly at the limit, the result depends on the signal phase and can lose the signal entirely. A practical system samples well above the Nyquist rate.

## References

- A. V. Oppenheim and R. W. Schafer, *Discrete-Time Signal Processing*, 3rd ed., Pearson, 2010, Ch. 4.
- MathWorks documentation: `stem`, `round`, `table`, `writetable`.

## AI assistance

The MATLAB code and this README were drafted with the help of Claude (Anthropic). The original reference repository was used only to understand the task requirements; no code or figures were copied from it. *Before submitting: review the code, run it yourself, and complete the AI-usage section in the format your course requires.*
