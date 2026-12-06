%% Lab 4: Noise and Filtering
% Base code: teacher's Lab 4 script from Moodle. Lines marked [added] save
% each figure as a PNG, fix the random seed and print the metrics for all
% filter/noise combinations. Needs the Image Processing Toolbox.

close all; clear; clc;
outFolder = fileparts(mfilename('fullpath'));   % [added]
rng(1);                                          % [added] repeatable noise
I = im2double(rgb2gray(imread('peppers.png')));

%% 1) Add different noise types
I_gauss = imnoise(I,'gaussian',0,0.01);
I_sp = imnoise(I,'salt & pepper',0.05);

figure; montage({I, I_gauss, I_sp},'Size',[1 3]);
title('Original | Gaussian noise | Salt & pepper noise');
saveFig(outFolder, 'fig1_noise.png');                        % [added]

%% 2) Compute simple quality metrics
MSE_gauss = immse(I_gauss, I);
MSE_sp = immse(I_sp, I);
fprintf('MSE Gaussian: %.4f | MSE S&P: %.4f\n', MSE_gauss, MSE_sp);
% [added] SNR = 10 log10(signal power / noise power), and PSNR
snrdB = @(J) 10*log10(sum(I(:).^2)/sum((J(:)-I(:)).^2));
fprintf('SNR Gaussian: %.2f dB | SNR S&P: %.2f dB\n', snrdB(I_gauss), snrdB(I_sp));
fprintf('PSNR Gaussian: %.2f dB | PSNR S&P: %.2f dB\n', psnr(I_gauss, I), psnr(I_sp, I));
fprintf('Pixels changed by S&P noise: %.1f %%\n', 100*mean(I_sp(:) ~= I(:)));

%% 3) Linear filtering (mean, Gaussian)
h_avg = fspecial('average',3);
I_avg_gauss = imfilter(I_gauss,h_avg,'replicate');
I_avg_sp = imfilter(I_sp,h_avg,'replicate');

h_gauss = fspecial('gaussian',[3 3],0.7);
I_gauss_gauss = imfilter(I_gauss,h_gauss,'replicate');
I_gauss_sp = imfilter(I_sp,h_gauss,'replicate');     % [added] for the full table

%% 4) Non-linear filtering (median)
I_med_gauss = medfilt2(I_gauss,[3 3]);
I_med_sp = medfilt2(I_sp,[3 3]);

figure; montage({I_avg_sp, I_med_sp, I_avg_gauss, I_med_gauss},'Size',[2 2]);
title('Top: Avg vs Median (S&P) | Bottom: Avg vs Median (Gaussian)');
saveFig(outFolder, 'fig4_avg_vs_median.png');                % [added]

%% 5) Compare metrics after filtering
fprintf('After filtering, MSE S&P avg=%.4f, med=%.4f\n',...
    immse(I_avg_sp,I), immse(I_med_sp,I));

% [added] full table for both noise types
names = {'Noisy (no filter)'; 'Mean 3x3'; 'Gaussian 3x3, s=0.7'; 'Median 3x3'};
G = {I_gauss; I_avg_gauss; I_gauss_gauss; I_med_gauss};
P = {I_sp; I_avg_sp; I_gauss_sp; I_med_sp};
T = table(names, cellfun(@(J) immse(J,I), G), cellfun(@(J) psnr(J,I), G), ...
    cellfun(@(J) immse(J,I), P), cellfun(@(J) psnr(J,I), P), ...
    'VariableNames', {'Filter','MSE_Gaussian','PSNR_Gaussian_dB','MSE_SaltPepper','PSNR_SaltPepper_dB'});
disp(T);
writetable(T, fullfile(outFolder, 'metrics.csv'));
fprintf('Filter on clean image (blur cost): MSE mean %.5f, median %.5f\n', ...
    immse(imfilter(I,h_avg,'replicate'),I), immse(medfilt2(I,[3 3]),I));

% [added] zoom on an edge region to see blur
r = 150:250; c = 200:300;
figure; montage({I(r,c), I_avg_sp(r,c), I_med_sp(r,c), I_med_gauss(r,c)}, 'Size', [1 4]);
title('Zoom: original | mean (S&P) | median (S&P) | median (Gaussian)');
saveFig(outFolder, 'fig5_zoom.png');

%% 6) Reflections
% - Which noise is best removed by median filter? Why?
% - Why does linear filtering blur edges more?
% - How could we design adaptive filters to preserve detail?
% -> Answers are in README.md.
% [added] one adaptive example: Wiener filter (wiener2) adapts to local variance
I_wien = wiener2(I_gauss, [5 5]);
fprintf('Adaptive wiener2 5x5 on Gaussian noise: MSE %.4f, PSNR %.2f dB\n', immse(I_wien,I), psnr(I_wien,I));

%% Local function [added]
function saveFig(folder, fileName)
fig = gcf;
if exist('theme', 'file') || exist('theme', 'builtin')
    theme(fig, 'light');
end
exportgraphics(fig, fullfile(folder, fileName), 'Resolution', 120);
end
