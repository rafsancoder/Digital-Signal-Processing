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
% ANSWERS_EX1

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
% ANSWERS_EX2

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
% ANSWERS_EX3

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
% ANSWERS_EX4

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
% ANSWERS_EX5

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

%% Exercise 6: answers
% ANSWERS_EX6
