%% Lab 1: Image as a 2D Signal (Sampling, Quantization, Histograms, Enhancement)
% Base code: teacher's Lab 1 script from Moodle. Lines marked [added] save
% each figure as a PNG and print numbers used in the README explanations.
% Needs the Image Processing Toolbox.

close all; clear; clc;
outFolder = fileparts(mfilename('fullpath'));   % [added]

%% 0) Load and inspect an image
if exist('peppers.png','file')
    I_rgb = imread('peppers.png');
else
    I_rgb = repmat(imread('cameraman.tif'),1,1,3); % fallback
end

figure; imshow(I_rgb); title('Original RGB');
saveFig(outFolder, 'fig0a_original_rgb.png');                % [added]

% Convert to grayscale (luminance)
if size(I_rgb,3)==3
    I = rgb2gray(I_rgb);
else
    I = I_rgb;
end
figure; imshow(I); title('Grayscale');
saveFig(outFolder, 'fig0b_grayscale.png');                   % [added]

% Basic info
fprintf('Class: %s | Range: [%g, %g] | Size: %d x %d\n', class(I), ...
    double(min(I(:))), double(max(I(:))), size(I,1), size(I,2));

%% 1) Quantization and dynamic range
I8 = I; % 8-bit (0..255)
I6 = uint8(floor(double(I)/4)*4); % ~6 bits (step 4)
I4 = uint8(floor(double(I)/16)*16); % ~4 bits (step 16)

figure; montage({I8,I6,I4},'Size',[1 3]);
title('Quantization: 8-bit vs ~6-bit vs ~4-bit');
saveFig(outFolder, 'fig1_quantization.png');                 % [added]

% [added] number of grey levels actually used, and the quantization error
fprintf('Grey levels used: 8-bit %d, ~6-bit %d, ~4-bit %d\n', ...
    numel(unique(I8)), numel(unique(I6)), numel(unique(I4)));
fprintf('RMS quantization error: ~6-bit %.2f, ~4-bit %.2f (grey levels)\n', ...
    rms(double(I6(:))-double(I(:))), rms(double(I4(:))-double(I(:))));

%% 2) Histogram and contrast stretching
figure;
subplot(1,2,1); imhist(I); title('Histogram (original)');
I_norm = mat2gray(I); % scales to [0,1]
I_stretch = imadjust(I,[0.2 0.8],[0 1]); % stretch mid-range
subplot(1,2,2); imhist(I_stretch); title('Histogram (stretched)');
saveFig(outFolder, 'fig2a_histograms.png');                  % [added]

figure; montage({I, im2uint8(I_norm), im2uint8(I_stretch)},'Size',[1 3]);
title('Original | Normalized | Contrast-stretched');
saveFig(outFolder, 'fig2b_contrast.png');                    % [added]

% [added] how the stretch changes the spread of grey levels
fprintf('Std of grey levels: original %.1f, stretched %.1f\n', ...
    std(double(I(:))), std(double(I_stretch(:))));
fprintf('Pixels clipped to 0 or 255 by the stretch: %.1f %%\n', ...
    100*mean(I_stretch(:)==0 | I_stretch(:)==255));

%% 3) Gamma correction (nonlinear amplitude scaling)
I_gamma_low = imadjust(I,[],[],0.6); % gamma < 1 brightens
I_gamma_high = imadjust(I,[],[],1.6); % gamma > 1 darkens
figure; montage({I,I_gamma_low,I_gamma_high},'Size',[1 3]);
title('Gamma: original | gamma=0.6 | gamma=1.6');
saveFig(outFolder, 'fig3_gamma.png');                        % [added]

fprintf('Mean grey level: original %.1f, gamma 0.6 %.1f, gamma 1.6 %.1f\n', ... % [added]
    mean(double(I(:))), mean(double(I_gamma_low(:))), mean(double(I_gamma_high(:))));

%% 4) Sampling and aliasing (downsample then upsample)
scale = 0.1; % 10% of size
I_small = imresize(I, scale, 'nearest'); % naive sampling
I_back = imresize(I_small, size(I), 'nearest');

figure; montage({I, I_small, I_back}, 'Size', [1 3]);
title('Original | Aggressively downsampled | Upscaled back (aliasing artifacts)');
saveFig(outFolder, 'fig4_sampling.png');                     % [added]

fprintf('Downsampled size: %d x %d\n', size(I_small,1), size(I_small,2)); % [added]

%% 5) OPTIONAL: Moire demo
% If you have a striped/high-frequency texture image, repeat Section 4 and
% observe interference patterns (moire).
% [added] A synthetic stripe pattern is used, so no extra image is needed.
[xx, ~] = meshgrid(1:512, 1:512);
stripes = uint8(127.5 + 127.5*cos(2*pi*xx/3.4));   % period 3.4 pixels
str_small = imresize(stripes, scale, 'nearest');
str_back  = imresize(str_small, size(stripes), 'nearest');
figure; montage({stripes, str_back}, 'Size', [1 2]);
title('Stripes, period 3.4 px | Downsampled x0.1 and upscaled (moire)');
saveFig(outFolder, 'fig5_moire.png');
% After sampling every 10th pixel the stripe frequency 1/3.4 cycles/px
% folds to |10/3.4 - 3| = 0.059 cycles per new pixel, i.e. a period of
% about 17 new pixels = 170 original pixels.
row = double(str_back(1,:));
[~, locs] = findpeaks(row, 'MinPeakProminence', 50);
fprintf('Moire stripe period after resampling: about %.0f px\n', median(diff(locs)));

%% 6) Short reflections (add to your report)
% 1) Relate bit-depth to visible banding/posterization you observed.
% 2) How does contrast stretching change the histogram and visibility of details?
% 3) Explain why aggressive downsampling causes aliasing (reference Nyquist).
% -> Answers are in README.md.

%% Local function [added]
function saveFig(folder, fileName)
fig = gcf;
if exist('theme', 'file') || exist('theme', 'builtin')
    theme(fig, 'light');
end
exportgraphics(fig, fullfile(folder, fileName), 'Resolution', 120);
end
