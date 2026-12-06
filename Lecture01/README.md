# Lecture 01 – Signal Visualization

> **Status: Implemented, not yet tested.** The script has not been run in MATLAB yet because the local MATLAB installation is incomplete. The figures and printed values below will be added after a real run.

## Objective

Create, plot and interpret simple sine waves in MATLAB:

1. Plot a 5 Hz sine wave with amplitude 1 for 1 second.
2. Compare sine waves of 2, 5 and 10 Hz.
3. Compare amplitudes 0.5, 1 and 2 at the same frequency.
4. Add random noise to a sine wave and compare it with the clean signal.
5. Save the figures as PNG files.

*Requirements were reconstructed from course material; check them against the assignment sheet on Moodle.*

## Theory

A continuous sine wave is

$$x(t) = A \sin(2\pi f t)$$

| Symbol | Meaning | Unit |
|---|---|---|
| $A$ | amplitude (peak value) | same unit as the signal |
| $f$ | frequency, cycles per second | Hz |
| $T = 1/f$ | period, duration of one cycle | s |

- Over a duration $D$, the wave completes $f \cdot D$ cycles. Higher frequency means more cycles in the same time.
- Changing $A$ scales the height only. The zero crossings and the period do not change.
- Additive noise: $x_\text{noisy}(t) = x(t) + w(t)$, where $w$ is zero-mean Gaussian noise with standard deviation $\sigma$.
- Signal-to-noise ratio: $\text{SNR} = 10\log_{10}(P_\text{signal}/P_\text{noise})$. For a sine wave, $P_\text{signal} = A^2/2$. For the noise, $P_\text{noise} = \sigma^2$.
  With $A = 1$ and $\sigma = 0.3$: $\text{SNR} = 10\log_{10}(0.5/0.09) \approx 7.45$ dB.

## Implementation

`lecture01_signal_visualization.m`

- The time vector uses 1000 points per second. That is much finer than the highest frequency (10 Hz), so the curves look continuous.
- Task 2 and Task 3 use loops instead of repeated code.
- In Task 3 every subplot uses the **same y-axis limits**. Without this, MATLAB rescales each subplot and all three waves look equally tall, which would hide the amplitude difference.
- `rng(0)` fixes the random noise so the figures are reproducible.
- The script prints the number of cycles for each frequency, the peak value for each amplitude, and the theoretical and measured SNR.
- Figures are written to `results/` next to the script, so the script works from any current folder.

## How to run

1. Open MATLAB and go to this folder (or open the script).
2. Run `lecture01_signal_visualization`.
3. Base MATLAB only, no toolboxes required.

Output files in `results/`:

| File | Content |
|---|---|
| `task1_sine_5Hz.png` | Task 1 |
| `frequency_comparison.png` | Task 2 |
| `amplitude_comparison.png` | Task 3 |
| `clean_vs_noisy_signal.png` | Task 4 |

## Expected results (theory, to be confirmed by the MATLAB run)

| Check | Expected value |
|---|---|
| Cycles in 1 s at 2 / 5 / 10 Hz | 2 / 5 / 10 |
| max \|x\| for A = 0.5 / 1 / 2 | 0.5 / 1 / 2 |
| SNR, theory | 7.45 dB |
| SNR, measured | close to 7.45 dB (varies slightly because the noise is random) |

## Discussion

- **Frequency:** the 10 Hz wave changes fastest and the 2 Hz wave has the lowest frequency. The difference is visible as the number of complete cycles in the same 1 s window.
- **Amplitude:** amplitude 2 gives the largest wave. Changing the amplitude does not change the frequency: the zero crossings stay at the same times. A real example is audio, where amplitude relates to loudness, or a sensor whose output voltage amplitude represents the measured quantity.
- **Noise:** the noisy signal is irregular, but at an SNR of about 7 dB the 5 Hz pattern is still clearly visible. Typical noise sources are thermal noise in electronics, electromagnetic interference from mains wiring and motors, and quantization in an ADC.

## Conclusion

Frequency controls how fast a signal oscillates, and amplitude controls how large it is. The two are independent. Additive noise hides details of the signal, and the SNR gives a single number for how strong the signal is compared with the noise.

## References

- A. V. Oppenheim and R. W. Schafer, *Discrete-Time Signal Processing*, 3rd ed., Pearson, 2010.
- MathWorks documentation: `sin`, `plot`, `tiledlayout`, `randn`, `rng`, `exportgraphics`.

## AI assistance

The MATLAB code and this README were drafted with the help of Claude (Anthropic). The original reference repository was used only to understand the task requirements; no code or figures were copied from it. *Before submitting: review the code, run it yourself, and complete the AI-usage section in the format your course requires.*
