# Computer Vision Coursework I — Image Processing Using MATLAB

COMP3204 Computer Vision (University of Southampton, 2025/26) coursework. Implements a MATLAB image-processing pipeline across two tasks: recovering hidden text from a mixed-noise image, and building a denoise → segment → post-process → template-match pipeline for a logo image.

## Task 1: Recovering Hidden Text from a Noisy Image

Starting from a grayscale image (`noisytext.png`) corrupted with mixed noise, the goal is to make the hidden text human-readable (not to produce a perfectly clean binary image).

**Noise identification** — histogram analysis, local standard deviation/entropy mapping, and zoomed visual inspection indicated a combination of low-mean **Gaussian noise** and **salt-and-pepper noise**.

**Denoising** — a median filter (for salt-and-pepper) was combined with each of:
- Median + Wiener filter
- Median + Gaussian filter
- Median + Non-Local Means filter

The Median + Gaussian combination was carried forward as it gave the strongest overall noise reduction while remaining suitable for contrast enhancement.

**Text enhancement pipeline**: CLAHE (contrast-limited adaptive histogram equalization) → unsharp masking (Laplacian-based sharpening) → morphological erosion.

**Recovered text:**
> A Village of Mormons - Over seven bun-d\*\*d Mormons reached this city from New York May 15th and carried with us till the early train \*\*\*tward not on this morning. There were enough of them to constitute a good mixed village.

**Parameter evaluation** (PSNR / SSIM against the clean reference image, `ref.png`), varying Gaussian sigma, CLAHE clip limit, and morphological kernel size:

| Pipeline | PSNR | SSIM |
|---|---|---|
| Original (sigma 2, clip 0.003, kernel 2) | 18.91 | **0.4444** |
| Trial 1 (clip 0.1, kernel 1) | 5.56 | 0.0995 |
| Trial 2 (sigma 3, clip 0.005, kernel 3) | **19.27** | 0.4113 |
| Trial 3 (clip 0.001, kernel 5) | 18.46 | 0.2090 |

The original pipeline gave the best SSIM (best text-edge preservation/readability), while Trial 2's larger Gaussian sigma gave the best PSNR (smoothest, least noisy) — illustrating that a numerically "better" denoised image is not always the most human-readable one.

## Task 2: Image Enhancement, Segmentation & Template Matching

Starting from a noisy grayscale University of Southampton Malaysia logo image, the goal is to produce a clean binary (text-on-black) image and locate text regions within it via template matching.

**Enhancement** — compared histogram equalization, Gaussian filtering, and unsharp masking; Gaussian filtering (sigma 1) gave the clearest text edges with least noise amplification, and sharpening after (not before) denoising performed best.

**Segmentation** — compared Otsu's method, adaptive thresholding, and manual (mean-based) thresholding on both the Gaussian-filtered image and the Gaussian+sharpened image. Otsu's method best preserved text edges; manual thresholding (mean − 30) gave the cleanest background with least misclassification.

**Post-processing** — compared hole-filling, morphological operations (dilation/erosion), and small-object removal (`bwareaopen`). Hole-filling was rejected as it fills letters that naturally contain holes (e.g. "o", "a"). Final pipeline: **dilation → noise removal → erosion → noise removal**, which best balanced text-contour completeness against background noise.

**Evaluation** — confusion matrix comparing the final binary output against the reference binary image:

| Metric | Value |
|---|---|
| Accuracy | 0.9655 |
| Precision | 0.7746 |
| Recall | 0.9940 |
| False Positive Rate | 0.0382 |

**Template matching** — using SSD and NCC on two templates ("UNIVERSITY OF" and "MALAYSIA") extracted from the processed binary image; both methods correctly located the templates' center points via score-map maxima.

## Repository Contents

- `Task1/Task1.m`, `Task1/*.png` — Task 1 code, noisy input, and reference images
- `Task2/Task2.m`, `Task2/*.jpg` — Task 2 code, reference logo image, and confusion matrix figure
- `report.pdf` — full written report and logbook covering both tasks

## Tech Stack

MATLAB, Image Processing Toolbox (median/Gaussian/Wiener/Non-Local Means filters, CLAHE via `adapthisteq`, `imsharpen`, morphological operations, Otsu/adaptive/manual thresholding, `normxcorr2`/SSD template matching, PSNR/SSIM evaluation).
