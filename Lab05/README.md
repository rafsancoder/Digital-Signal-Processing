# Lab 5 — Edge Detection and Segmentation

Script: [`Lab05_edges_segmentation.m`](Lab05_edges_segmentation.m). It is the teacher's Lab 5 code. Lines marked `[added]` save every figure and print the numbers used below. It ran without errors in **MATLAB R2026b (MATLAB Online)** with the Image Processing Toolbox. Image: `peppers.png` (MATLAB sample image, not uploaded), grey, double [0, 1].

Output of the run:

```
Method      Edge px   Components    Mean length
Sobel          4757          336           14.2
Prewitt        4740          336           14.1
Canny          6821           89           76.6
LoG            8386          622           13.5
Sobel    pixels inside a 2x2 block of edge pixels: 0.0 %
Prewitt  pixels inside a 2x2 block of edge pixels: 0.0 %
Canny    pixels inside a 2x2 block of edge pixels: 0.4 %
LoG      pixels inside a 2x2 block of edge pixels: 0.1 %
Otsu level: 0.396 (grey level 101 of 255), foreground 27.5 %
Regions: 89, smaller than 50 px: 73, largest areas: [19430 15683 5043 2978 2965]
```

("Components" = connected groups of edge pixels. "Mean length" = edge pixels per component.)

## 1) Sobel and Prewitt

![Sobel and Prewitt](fig1_sobel_prewitt.png)

Both compute the gradient with a 3 × 3 derivative kernel and threshold its magnitude. MATLAB then thins the result to 1-pixel lines. They give almost the same map (4757 vs 4740 pixels). Edges are found where the brightness changes quickly, which is the high-frequency content. Many edges are **broken**: 336 separate pieces, only 14 pixels long on average.

## 2) Canny

![Canny](fig2_canny.png)

Canny smooths with a Gaussian, computes the gradient, thins the edges (non-maximum suppression), then uses **two thresholds** with hysteresis (here 0.05 and 0.2). Weak edge pixels are kept only if they connect to strong ones. The result has long, continuous contours: only 89 pieces with a mean length of 77 pixels, about 5× longer than Sobel.

## 3) Laplacian of Gaussian

![LoG](fig3_log.png)
![Zoom](fig3b_zoom.png)

LoG smooths with a Gaussian, takes the second derivative and marks the **zero crossings**. It finds the most edge pixels (8386), but also the most small fragments (622). Zero crossings appear for every small change in brightness, including texture and weak shading, so there are many short spurious contours.

## 4) Otsu threshold

![Otsu](fig4_otsu.png)
![Histogram with threshold](fig4b_histogram_otsu.png)

`graythresh` chose **0.396** (grey level 101). Pixels above it become foreground (27.5 % of the image). The bright peppers and garlic are separated from the dark background. Dark red peppers have about the same grey level as the background, so they are largely missed (for example the large peppers on the left). A global threshold on brightness cannot tell objects apart by colour.

## 5) Labelling

![Labels](fig5_labels.png)

`bwlabel` found **89 regions**, but 73 of them are smaller than 50 pixels: specks of highlight and noise, not objects. The largest regions (19 430 and 15 683 pixels) are groups of touching peppers merged into one region. A clean count would need cleaning with `bwareaopen` / `imopen` and splitting touching objects, for example with a watershed.

## 6) Reflections

- **Thinnest, cleanest edges?** All four maps are 1 pixel thick (almost no edge pixel sits in a 2 × 2 block). **Canny** gives the cleanest result: the fewest fragments (89) and the longest connected contours. LoG gives the most clutter (622 fragments).
- **Why is Canny better than simple gradient filters?** Gaussian smoothing first reduces noise. Non-maximum suppression keeps only the peak of each edge. Hysteresis with two thresholds keeps weak edge pixels that continue a strong edge, but drops isolated weak responses. This fills the gaps that one threshold leaves in Sobel and Prewitt, and it removes noise.
- **Otsu and histogram thresholding.** Otsu looks at the grey-level histogram and tests every possible threshold. It chooses the one that maximizes the variance *between* the two classes, which is the same as minimizing the variance within each class. It works well when the histogram has two clear peaks. With several objects of different brightness, as in this image, one global threshold is a compromise.

## AI usage

I used Claude to help add the figure export, the edge-map statistics and the region-size count, and to check my explanations. I ran the script in MATLAB and checked the descriptions against the figures.
