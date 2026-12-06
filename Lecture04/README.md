# Lecture 04 – Discrete-Time Signals and the Z-Transform

> **Status: Implemented, not yet tested.** The script has not been run in MATLAB yet because the local MATLAB installation is incomplete. The values below are hand calculations, also checked with NumPy.

## Objective

1. Represent $x[n] = [1, 2, 1]$ and its Z-transform, and delay it by one sample.
2. Implement the filter $y[n] = 0.5x[n] + 0.5x[n-1]$ and check its output against a hand calculation.
3. Change the filter to $H(z) = 0.8 + 0.2z^{-1}$ and explain the difference.

*Requirements were reconstructed from course material; check them against the assignment sheet on Moodle.*

## Theory

**Z-transform of a finite sequence:**

$$X(z) = \sum_n x[n]\,z^{-n} \quad\Rightarrow\quad X(z) = 1 + 2z^{-1} + z^{-2}$$

| Term | Sample | Value |
|---|---|---|
| $1 = 1\cdot z^{0}$ | $x[0]$ | 1 |
| $2z^{-1}$ | $x[1]$ | 2 |
| $z^{-2}$ | $x[2]$ | 1 |

The power of $z^{-1}$ gives the sample index, and the coefficient gives the sample value.

**Delay property:** $x[n-1] \leftrightarrow z^{-1}X(z)$. Multiplying by $z^{-1}$ adds 1 to every exponent, which moves every sample one position later:

$$z^{-1}X(z) = z^{-1} + 2z^{-2} + z^{-3} \quad\leftrightarrow\quad [0, 1, 2, 1]$$

**FIR filter:** $Y(z) = H(z)X(z)$ with $H(z) = b_0 + b_1 z^{-1}$. In MATLAB, `b = [b0 b1]` lists the coefficients of $z^0, z^{-1}$, and `a = 1` means there is no feedback (no previous outputs are used). Multiplying polynomials in $z^{-1}$ is the same as convolving their coefficient vectors, so `filter(b,1,x)` and `conv(b,x)` give the same samples.

## Implementation

`lecture04_z_transform.m`

- Signals are stored as coefficient vectors in powers of $z^{-1}$. The delay is computed as `conv([0 1], x)`, which is literally multiplication by $z^{-1}$.
- The input is padded with one zero so the output shows $y[3]$, the last non-zero output sample.
- The script compares the `filter()` output with the hand calculation and with `conv()`, and prints **PASS/FAIL** for each check.
- Four figures are saved automatically: original/delayed, 50/50 output, 80/20 output, and a comparison.

## How to run

Run `lecture04_z_transform` in MATLAB. Base MATLAB only.

Output in `results/`: `original_delayed.png`, `output_50_50.png`, `output_80_20.png`, `output_comparison.png`.

## Hand calculations (expected output)

$y[n] = 0.5x[n] + 0.5x[n-1]$, with $x[-1] = x[3] = 0$:

| n | 50/50 filter | 80/20 filter |
|---|---|---|
| 0 | 0.5·1 + 0.5·0 = **0.5** | 0.8·1 + 0.2·0 = **0.8** |
| 1 | 0.5·2 + 0.5·1 = **1.5** | 0.8·2 + 0.2·1 = **1.8** |
| 2 | 0.5·1 + 0.5·2 = **1.5** | 0.8·1 + 0.2·2 = **1.2** |
| 3 | 0.5·0 + 0.5·1 = **0.5** | 0.8·0 + 0.2·1 = **0.2** |

## Discussion

- **Delay:** the delayed signal $[0, 1, 2, 1]$ has the Z-transform $z^{-1} + 2z^{-2} + z^{-3} = z^{-1}X(z)$. A one-sample delay is a multiplication by $z^{-1}$ because every exponent increases by one, which is exactly what "every sample moves one step later" means.
- **`b = [0.5 0.5]`:** the first element multiplies the current input $x[n]$ (the $z^0$ term), and the second multiplies the previous input $x[n-1]$ (the $z^{-1}$ term).
- **80/20 filter:** the current input has more influence, with weight 0.8 against 0.2. The output therefore follows the input more closely: it rises faster (0.8 vs 0.5 at n = 0) and falls faster (0.2 vs 0.5 at n = 3). The 50/50 filter smooths more.
- In both filters the coefficients add up to 1, so a constant input passes through unchanged (DC gain $H(1) = 1$).

## Conclusion

The Z-transform turns a sequence into a polynomial in $z^{-1}$. A delay becomes multiplication by $z^{-1}$, and filtering becomes multiplication by $H(z)$. In MATLAB, both are convolutions of coefficient vectors.

## References

- A. V. Oppenheim and R. W. Schafer, *Discrete-Time Signal Processing*, 3rd ed., Pearson, 2010, Ch. 3.
- MathWorks documentation: `filter`, `conv`, `stem`.

## AI assistance

The MATLAB code and this README were drafted with the help of Claude (Anthropic). The original reference repository was used only to understand the task requirements; no code or figures were copied from it. *Before submitting: review the code, run it yourself, and complete the AI-usage section in the format your course requires.*
