# MATLAB Assignment on Z-Transform and Sample Delays

Script: [`Lecture04_z_transform.m`](Lecture04_z_transform.m). It contains the teacher's Part 1 and Part 2 code, and then Part 2 again with H(z) = 0.8 + 0.2z⁻¹ for question 6. It ran in MATLAB R2026b (MATLAB Online) without errors. No Symbolic Math Toolbox is used.

## Screenshots

**Original and delayed signal**

![Original and delayed](part1_original_and_delayed.png)

**Input and output, H(z) = 0.5 + 0.5z⁻¹**

![Output 0.5 0.5](part2_output_05_05.png)

**Input and output, H(z) = 0.8 + 0.2z⁻¹**

![Output 0.8 0.2](part3_output_08_02.png)

MATLAB output:

```
Output samples (b = [0.5 0.5]):
    0.5000    1.5000    1.5000    0.5000
Hand calculation matches filter(): 1
Output samples (b = [0.8 0.2]):
    0.8000    1.8000    1.2000    0.2000
```

## Answers

**1. Which sample does each term in X(z) represent?**

X(z) = 1 + 2z⁻¹ + z⁻². The power of z⁻¹ is the sample index:

| Term | Sample |
|---|---|
| 1 = 1·z⁰ | x[0] = 1 |
| 2z⁻¹ | x[1] = 2 |
| z⁻² | x[2] = 1 |

**2. Z-transform of the delayed signal.** x[n−1] has the samples 0, 1, 2, 1 at n = 0…3. So Z{x[n−1]} = z⁻¹ + 2z⁻² + z⁻³ = z⁻¹·X(z).

**3. Why does a one-sample delay multiply X(z) by z⁻¹?** In X(z) = Σ x[n]z⁻ⁿ, every sample x[n] is attached to z⁻ⁿ. A one-sample delay moves every sample from position n to n + 1, so each term becomes x[n]z⁻⁽ⁿ⁺¹⁾ = z⁻¹·x[n]z⁻ⁿ. Since every term gains the same factor z⁻¹, the whole transform is multiplied by z⁻¹. The stem plots show the same values, just shifted one position to the right.

**4. y[n] = 0.5x[n] + 0.5x[n−1] by hand** (x = [1 2 1 0], x[−1] = 0):

| n | Calculation | y[n] |
|---|---|---|
| 0 | 0.5·1 + 0.5·0 | 0.5 |
| 1 | 0.5·2 + 0.5·1 | 1.5 |
| 2 | 0.5·1 + 0.5·2 | 1.5 |
| 3 | 0.5·0 + 0.5·1 | 0.5 |

This is identical to MATLAB's `filter` output. The script also checks it automatically: "Hand calculation matches filter(): 1".

**5. How does b = [0.5 0.5] represent H(z)?** `b(1)` multiplies z⁰, the current input x[n]. `b(2)` multiplies z⁻¹, the input delayed by one sample, x[n−1]. So b = [0.5 0.5] means H(z) = 0.5 + 0.5z⁻¹. `a = 1` means there is no feedback from earlier outputs.

**6. H(z) = 0.8 + 0.2z⁻¹, b = [0.8 0.2].** The output becomes 0.8, 1.8, 1.2, 0.2. The **current** input sample x[n] now has more influence (weight 0.8) than the previous one (weight 0.2). As a result, the output follows the input closely: the peak is at n = 1, like the input's peak, and is 1.8 instead of 1.5. Only a small part of the previous sample leaks into the output, for example y[3] = 0.2. With equal weights, the output was a symmetric average of two neighbours.

## AI Usage

- **Tool used:** Claude
- **How I used it:** to organise the teacher's code into one script with saved figures and an automatic check of the hand calculation, and to help word the explanations.
- **What I verified or changed:** I ran the script in MATLAB and calculated y[0]–y[3] by hand for both systems. I checked that they equal the printed outputs and the stem plots. The teacher's code for Parts 1 and 2 is unchanged apart from saving the figures.
