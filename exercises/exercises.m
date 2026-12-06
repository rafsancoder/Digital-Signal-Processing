%% In-class exercises — Image processing
% DSP course, Savonia 2026. One section per exercise, followed by the short
% answers to the "Think about" questions. Images are MATLAB sample images
% from the Image Processing Toolbox (cameraman.tif, pout.tif, coins.png);
% they are identified by filename and not uploaded.

rng(0);   % repeatable noise

%% Exercise 1: pixels and quantization
I = imread('cameraman.tif');
fprintf('cameraman.tif: size %d x %d, class %s, range [%d, %d]\n', ...
    size(I,1), size(I,2), class(I), min(I(:)), max(I(:)));

% Quantize to b bits: keep 2^b levels, show each level at the centre of its bin
quant = @(X, b) uint8(floor(double(X)/2^(8-b))*2^(8-b) + 2^(8-b)/2 - 0.5*(b==8));
I4 = quant(I, 4);  I2 = quant(I, 2);  I1 = quant(I, 1);
fprintf('Grey levels used: 8 bit %d, 4 bit %d, 2 bit %d, 1 bit %d\n', ...
    numel(unique(I)), numel(unique(I4)), numel(unique(I2)), numel(unique(I1)));
figure; montage({I, I4, I2, I1}, 'Size', [1 4]);
title('8 bit | 4 bit | 2 bit | 1 bit');

% Downsample by 8: plain decimation (no filter) vs imresize (antialiasing)
Id_plain  = I(1:8:end, 1:8:end);
Id_resize = imresize(I, 1/8);                 % bicubic with antialiasing
fprintf('Downsampled size: %d x %d\n', size(Id_plain,1), size(Id_plain,2));
up = @(X) imresize(X, 8, 'nearest');          % enlarge only for display
figure; montage({up(Id_plain), up(Id_resize)}, 'Size', [1 2]);
title('Every 8th pixel (no filter) | imresize(I, 1/8)');

% Close look at the bottom rows (grass texture)
figure; montage({up(Id_plain(25:32, 1:32)), up(Id_resize(25:32, 1:32))}, 'Size', [2 1]);
title('Bottom rows (grass) - top: no filter, bottom: imresize');
fprintf('Std of difference between the two downsampled images: %.1f grey levels\n', ...
    std(double(Id_plain(:)) - double(Id_resize(:))));

%% Exercise 1: answers
% *Bit depth.* At 4 bits (16 levels) the image looks almost the same as
% 8 bits; the steps are only visible in smooth areas such as the sky when
% you zoom in. At 2 bits (4 levels) it is strongly posterized, but the
% cameraman, the camera and the tripod are still easy to recognize. At 1 bit
% (2 levels, shown as two grey values) only a two-tone silhouette is left:
% the dark coat and tripod against a light sky, while the face, the coat
% texture and the buildings are gone. So I stop recognizing *details* at
% 2 bits and the *scene* only at 1 bit.
%
% *Aliasing.* Both versions are 32 x 32. Taking every 8th pixel without a
% filter keeps single samples of fine texture, so the grass, the coat and the
% tripod legs turn into random, too-sharp dots and broken lines (aliasing).
% imresize low-pass filters first (antialiasing), so the result is smoother.
% The two versions differ by 31.2 grey levels (std), which is mostly this
% aliased high-frequency content. Aliasing is visible where the image has
% detail finer than 8 pixels: the grass at the bottom and the tripod.

%% Exercise 2: degrade an image
J = im2double(I);
Jg  = imnoise(J, 'gaussian', 0, 0.01);        % additive Gaussian noise
Jsp = imnoise(J, 'salt & pepper', 0.05);      % impulse noise
hm  = fspecial('motion', 15, 30);             % 15 px long, 30 degrees
Jm  = imfilter(J, hm, 'replicate');           % motion blur
ramp = repmat(linspace(0.2, 1, size(J,2)), size(J,1), 1);   % dark left -> bright right
Jr  = J .* ramp;                              % brightness ramp (multiplicative)

figure; montage({J, Jg, Jsp, Jm, Jr}, 'Size', [1 5]);
title('Original | Gaussian | Salt & pepper | Motion blur | Brightness ramp');
fprintf('Noise added: Gaussian std of (Jg - J) = %.3f, S&P pixels changed = %.1f %%\n', ...
    std(Jg(:) - J(:)), 100*mean(Jsp(:) ~= J(:)));
fprintf('Ramp: Jr./J ranges from %.2f to %.2f (depends on column, not on noise)\n', ...
    min(ramp(:)), max(ramp(:)));

%% Exercise 2: answers
% *Additive or multiplicative?* Gaussian noise is additive: a random
% value (std 0.095) is added to every pixel, independent of the image.
% Salt & pepper replaces 4.9 % of the pixels with 0 or 1 (impulse noise);
% it is not a sum but a replacement. Motion blur is a convolution with a
% 15 px line kernel at 30 degrees (linear, shift-invariant). The brightness
% ramp is multiplicative: each pixel is multiplied by 0.2...1.0 depending
% on its column, so dark pixels change little and bright pixels a lot.
%
% *Which noise will the median filter fix?* Salt & pepper. The black and
% white dots are outliers in each 3 x 3 window, and the median ignores
% outliers. Gaussian noise changes every pixel a little, so the median
% has no outlier to remove (see Exercise 4).

%% Exercise 3: contrast and geometry
P = imread('pout.tif');
fprintf('pout.tif: size %d x %d, grey range [%d, %d]\n', size(P,1), size(P,2), min(P(:)), max(P(:)));
Padj = imadjust(P);                           % stretch 1%..99% to full range
Pg05 = imadjust(P, [], [], 0.5);              % gamma 0.5
Pg2  = imadjust(P, [], [], 2);                % gamma 2
Peq  = histeq(P);                             % histogram equalization

figure; montage({P, Padj, Pg05, Pg2, Peq}, 'Size', [1 5]);
title('Original | imadjust | gamma 0.5 | gamma 2 | histeq');
figure; tiledlayout(1, 5, 'TileSpacing', 'compact');
names = {'Original', 'imadjust', 'gamma 0.5', 'gamma 2', 'histeq'};
imgs  = {P, Padj, Pg05, Pg2, Peq};
for k = 1:5
    [cnt, xb] = imhist(imgs{k});
    nexttile; bar(xb, cnt, 1, 'EdgeColor', 'none'); xlim([0 255]); title(names{k});
    fprintf('%-9s mean %5.1f  std %5.1f  range [%3d, %3d]\n', names{k}, ...
        mean(double(imgs{k}(:))), std(double(imgs{k}(:))), min(imgs{k}(:)), max(imgs{k}(:)));
end

% Enlarge a 40 x 40 patch (around the eye) by 8
patch = P(81:120, 101:140);
Pn = imresize(patch, 8, 'nearest');
Pb = imresize(patch, 8, 'bicubic');
figure; montage({Pn, Pb}, 'Size', [1 2]);
title('40x40 patch x8: nearest | bicubic');
fprintf('Distinct grey levels in the enlarged patch: nearest %d, bicubic %d\n', ...
    numel(unique(Pn)), numel(unique(Pb)));

%% Exercise 3: answers
% *Which method looks best?* pout.tif only uses grey levels 74...224 (std
% 23.2), so it looks flat. imadjust stretches the range to 0...255 (std 69.5)
% and histeq spreads it over the whole range (std 74.8). histeq gives
% the strongest contrast but looks harsher; I think imadjust looks the most
% natural. Gamma 0.5 brightens (mean 110 -> 167) but
% squeezes everything into 137...239, so it looks washed out; gamma 2 darkens
% (mean 50).
%
% *Why does gamma < 1 brighten?* imadjust maps out = in^gamma with values
% in 0...1. For 0 < in < 1 and gamma < 1, in^gamma > in (for example
% 0.25^0.5 = 0.5). Dark values are raised the most, white stays at 1.
%
% *Bicubic vs nearest.* Nearest copies each pixel into an 8 x 8 block, so
% the enlarged patch is blocky and keeps only the original 55 grey levels.
% Bicubic interpolates a smooth curve through 4 x 4 neighbours, so it
% creates new in-between values (72 levels) and smooth transitions. Edges
% look softer instead of stair-stepped. It cannot add real detail.

%% Exercise 4: filter and compare
filters = {'Mean 3x3', @(X) imfilter(X, fspecial('average', 3), 'replicate'); ...
           'Gaussian sigma 1', @(X) imgaussfilt(X, 1); ...
           'Median 3x3', @(X) medfilt2(X, [3 3], 'symmetric')};
noisy = {Jg, Jsp};
PSNR = zeros(3, 2);
out = cell(3, 2);
for f = 1:3
    for n = 1:2
        out{f,n} = filters{f,2}(noisy{n});
        PSNR(f,n) = psnr(out{f,n}, J);
    end
end
T = table(filters(:,1), PSNR(:,1), PSNR(:,2), ...
    'VariableNames', {'Filter', 'PSNR_Gaussian_dB', 'PSNR_SaltPepper_dB'});
fprintf('PSNR of the noisy images: Gaussian %.2f dB, salt & pepper %.2f dB\n', psnr(Jg, J), psnr(Jsp, J));
disp(T);
figure; montage([out(:,1)' out(:,2)'], 'Size', [2 3]);
title('Top: Gaussian noise, bottom: salt & pepper | mean, Gaussian, median');

% Spectrum of the original and of the motion-blurred image
S  = log(1 + abs(fftshift(fft2(J))));
Sm = log(1 + abs(fftshift(fft2(Jm))));
figure; tiledlayout(1, 2, 'TileSpacing', 'compact');
nexttile; imshow(S, []);  title('Spectrum, original');
nexttile; imshow(Sm, []); title('Spectrum, motion blur 15 px, 30°');
[M, N] = size(J); [u, v] = meshgrid((-N/2):(N/2-1), (-M/2):(M/2-1));
hi = sqrt(u.^2 + v.^2) > 32;                  % outer part of the spectrum
E  = abs(fftshift(fft2(J))).^2;  Em = abs(fftshift(fft2(Jm))).^2;
fprintf('Share of spectral energy outside radius 32: original %.2f %%, blurred %.2f %%\n', ...
    100*sum(E(hi))/sum(E(:)), 100*sum(Em(hi))/sum(Em(:)));

%% Exercise 4: answers
% *Which filter wins for which noise?* For Gaussian noise all three are
% close (24.3...24.8 dB from 20.4 dB); the Gaussian filter (sigma 1) is the
% best, 24.80 dB, because averaging reduces random noise and its smooth
% weights blur edges less than the box. For salt & pepper the median is
% clearly best, 26.94 dB from 18.21 dB, while mean (23.55 dB) and Gaussian
% (24.07 dB) only spread each dot into a grey blob. The values are lower
% than on a smooth image, because cameraman.tif has a lot of fine texture
% (grass) that every 3 x 3 filter also changes.
%
% *What changes in the spectrum when you blur?* Blurring is a low-pass
% filter. The energy outside radius 32 drops from 1.89 % to 0.12 % of the
% total. The motion kernel is a 15 px line at 30 degrees, so its
% spectrum is a sinc across that direction: the blurred spectrum shows dark
% parallel stripes (zeros of the sinc) perpendicular to the motion, and the
% high frequencies along the motion direction are removed.

%% Exercise 5: edges
Es = edge(J, 'sobel');
Ec = edge(J, 'canny');
figure; montage({Es, Ec}, 'Size', [1 2]); title('Sobel | Canny (default)');
fprintf('Edge pixels on the clean image: Sobel %d, Canny %d\n', nnz(Es), nnz(Ec));

sig = [1 2 3];
Ecs = cell(1, 3);
for k = 1:3
    Ecs{k} = edge(J, 'canny', [], sig(k));
    fprintf('Canny sigma %d: %d edge pixels\n', sig(k), nnz(Ecs{k}));
end
figure; montage(Ecs, 'Size', [1 3]); title('Canny sigma = 1 | 2 | 3');

% Canny on the noisy image (Gaussian noise from Exercise 2)
En_raw    = edge(Jg, 'canny', [], 1);                 % little smoothing
En_smooth = edge(imgaussfilt(Jg, 2), 'canny', [], 1); % extra Gaussian smoothing first
Eref      = edge(J, 'canny', [], 1);                  % clean reference, same settings
figure; montage({Eref, En_raw, En_smooth}, 'Size', [1 3]);
title('Clean | Noisy, no smoothing | Noisy, imgaussfilt(2) first');
fprintf('Canny sigma 1: clean %d, noisy %d, noisy + smoothing %d edge pixels\n', ...
    nnz(Eref), nnz(En_raw), nnz(En_smooth));
fprintf('Edge pixels removed by smoothing: %d (%.0f %%)\n', ...
    nnz(En_raw) - nnz(En_smooth), 100*(nnz(En_raw) - nnz(En_smooth))/nnz(En_raw));

%% Exercise 5: answers
% *How does sigma change the edge map?* Sigma is the width of Canny's
% smoothing Gaussian. On the clean image the number of edge pixels drops
% from 7816 (sigma 1) to 4413 (sigma 2) and 2780 (sigma 3). A small sigma
% finds fine texture (grass, coat) and many short edges; a large sigma keeps
% only the main outlines (the man, the camera, the horizon), and the edges
% are smoother but less exactly placed. Sobel (default threshold) finds 2503
% pixels but broken lines.
%
% *How many false edges does smoothing remove?* On the noisy image Canny
% with sigma 1 finds 19372 edge pixels, 2.5 times the 7816 of the clean
% image, so about 11500 are false edges from the noise. Smoothing first with
% imgaussfilt(sigma 2) gives 5185 pixels: 14187 (73 %) fewer. That is fewer
% than in the clean sigma-1 map, so smoothing also removes some real fine
% edges. The pixel count only says how many edges, not whether they are
% correct.

%% Exercise 6: segment and measure
C = imread('coins.png');
level = graythresh(C);
BW0 = imbinarize(C, level);
BW1 = imopen(BW0, strel('disk', 3));          % remove small specks and thin bridges
BW2 = imfill(BW1, 'holes');                   % fill dark spots inside coins
BW3 = bwareaopen(BW2, 100);                   % drop anything below 100 px
figure; montage({C, BW0, BW1, BW2, BW3}, 'Size', [1 5]);
title('coins.png | Otsu | imopen | imfill | bwareaopen');
cnt = @(B) max(bwlabel(B), [], 'all');
holes = @(B) nnz(imfill(B, 'holes') & ~B);
fprintf('Otsu level %.3f (grey %d)\n', level, round(255*level));
fprintf('%-11s objects %3d   hole pixels %4d   foreground %5d px\n', ...
    'Otsu', cnt(BW0), holes(BW0), nnz(BW0), 'imopen', cnt(BW1), holes(BW1), nnz(BW1), ...
    'imfill', cnt(BW2), holes(BW2), nnz(BW2), 'bwareaopen', cnt(BW3), holes(BW3), nnz(BW3));

[L, num] = bwlabel(BW3);
stats = regionprops(L, 'Area', 'Centroid');
area = [stats.Area]'; cent = round(vertcat(stats.Centroid));
coinTable = table((1:num)', area, cent(:,1), cent(:,2), ...
    'VariableNames', {'Coin', 'Area_px', 'Centroid_x', 'Centroid_y'});
disp(coinTable);
[~, iMax] = max(area);
fprintf('Coins found: %d. Largest: coin %d, %d px at (%d, %d)\n', num, iMax, area(iMax), cent(iMax,1), cent(iMax,2));
figure; imshow(label2rgb(L, 'jet', 'k', 'shuffle')); hold on;
for k = 1:num
    text(cent(k,1), cent(k,2), sprintf('%d\n%d', k, area(k)), 'Color', 'w', ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 8);
end
hold off; title(sprintf('%d labelled coins (number and area in px)', num));

% Check: fill the holes BEFORE opening, so the ring of the dark coin is
% filled before imopen can break it
BWalt = bwareaopen(imopen(imfill(BW0, 'holes'), strel('disk', 3)), 100);
statsAlt = regionprops(BWalt, 'Area', 'Centroid');
cAlt = vertcat(statsAlt.Centroid);
[~, i5] = min(hypot(cAlt(:,1) - cent(5,1), cAlt(:,2) - cent(5,2)));
fprintf('imfill before imopen: %d objects, coin at (%d, %d) now %d px (was %d px)\n', ...
    numel(statsAlt), round(cAlt(i5,1)), round(cAlt(i5,2)), statsAlt(i5).Area, area(5));

%% Exercise 6: answers
% *Which step removed which artifact?* Otsu (level 0.494) gives 15
% objects and 863 hole pixels. Most of the holes belong to coin 5 (top
% centre, label 5 in the figure): this coin is darker than the threshold,
% so only its bright relief survives, as a broken ring with holes. imopen
% (disk, radius 3) removes the small bright specks (15 -> 11 objects), but
% it also breaks that ring open, so its holes are no longer enclosed
% (863 -> 11 hole pixels). imfill then fills only the last 11 hole pixels,
% and bwareaopen(100) removes one remaining speck (11 -> 10 objects).
%
% *Which coin is the largest?* Coin 4 at (120, 209) with 2737 px. The
% coins fall into two size groups: about 1850...1900 px (coins 2, 9, 10,
% the dimes) and about 2500...2740 px (the nickels). Coin 5 measures only
% 440 px, but that is a segmentation error, not a small coin: in the photo
% it is a whole coin, only darker than the others. The check
% above shows the effect of the step order: with imfill *before* imopen the
% same coin is measured again (see the printed area). Otherwise a local
% threshold (adaptthresh) would be needed for the dark coin.
%
% *Do touching coins merge?* No: in coins.png the coins do not touch, so
% each coin is its own region (10 regions for 10 coins). If they touched,
% Otsu + imfill would join them into one region with a wrong area; that
% would need imerode or a watershed to split them.
