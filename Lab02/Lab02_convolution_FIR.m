%% Lab 2: 2D Convolution & FIR Filters (Blur, Sharpen, Edges)
% Base code: teacher's Lab 2 script from Moodle. Lines marked [added] save
% each figure as a PNG and print numbers used in the README explanations.
% Needs the Image Processing Toolbox.

close all; clear; clc;
outFolder = fileparts(mfilename('fullpath'));   % [added]

if exist('peppers.png','file')
    I0 = imread('peppers.png');
else
    I0 = repmat(imread('cameraman.tif'),1,1,3);
end
I = im2double(rgb2gray(I0));

%% 1) Delta image & impulse response
delta = zeros(101,101); delta(51,51) = 1;
h_avg = ones(3,3)/9;
H_vis = conv2(delta, h_avg, 'same');
figure; imagesc(H_vis); axis image off; colorbar; title('Impulse response of 3x3 average');
saveFig(outFolder, 'fig1_impulse_response.png');             % [added]
fprintf('Impulse response equals the kernel: %d (sum %.3f)\n', ...  % [added]
    isequal(H_vis(50:52,50:52), h_avg), sum(H_vis(:)));

%% 2) Low-pass: box vs Gaussian, separability
h_box3 = ones(3,3)/9;
h_box7 = ones(7,7)/49;
sigma = 1.2;
g1d = fspecial('gaussian',[1 7], sigma);
h_gauss = g1d'*g1d; % separable

I_box3 = imfilter(I, h_box3, 'replicate');
I_box7 = imfilter(I, h_box7, 'replicate');
I_gauss = imfilter(I, h_gauss, 'replicate');

figure; montage({I, I_box3, I_box7, I_gauss},'Size',[1 4]);
title('Original | Box 3x3 | Box 7x7 | Gaussian (separable)');
saveFig(outFolder, 'fig2_lowpass.png');                      % [added]

% [added] Frequency responses: box has side lobes, Gaussian does not
Hbox = abs(fftshift(fft(ones(1,7)/7, 256)));
Hg   = abs(fftshift(fft(g1d, 256)));
fr   = (-128:127)/256;
figure; plot(fr, 20*log10(Hbox+1e-12), fr, 20*log10(Hg+1e-12)); grid on;
ylim([-80 5]); xlabel('Frequency (cycles/pixel)'); ylabel('|H| (dB)');
legend('Box, 7 taps', 'Gaussian, 7 taps, \sigma = 1.2'); title('1D frequency responses');
saveFig(outFolder, 'fig2b_frequency_response.png');
pos = fr > 0;
fprintf('Highest side lobe above 0.2 cyc/px: box %.1f dB, Gaussian %.1f dB\n', ...
    20*log10(max(Hbox(pos & fr > 0.2))), 20*log10(max(Hg(pos & fr > 0.2))));

% [added] Separability: two 1D passes give the same result
I_sep = imfilter(imfilter(I, g1d', 'replicate'), g1d, 'replicate');
fprintf('Max difference, 2D Gaussian vs two 1D passes: %.2g\n', max(abs(I_sep(:)-I_gauss(:))));
k = 31; hb = ones(k)/k^2; hb1 = ones(1,k)/k;
tic; for r = 1:5, A = conv2(I, hb, 'same'); end; t2 = toc/5;
tic; for r = 1:5, B = conv2(hb1, hb1, I, 'same'); end; t1 = toc/5;
fprintf('31x31 box: 2D conv %.1f ms (%d mult/pixel), separable %.1f ms (%d mult/pixel), max diff %.1g\n', ...
    1000*t2, k^2, 1000*t1, 2*k, max(abs(A(:)-B(:))));

%% 3) Unsharp masking (sharpen)
I_blur = imfilter(I, h_gauss, 'replicate');
mask = I - I_blur; % high-frequency
gain = 1.0;
I_sharp = max(min(I + gain*mask,1),0);

figure; montage({I, I_blur, mask, I_sharp},'Size',[1 4]);
title('Original | Blur | High-freq mask | Sharpened');
saveFig(outFolder, 'fig3_unsharp.png');                      % [added]
fprintf('Mean gradient magnitude: original %.4f, sharpened %.4f\n', ... % [added]
    mean(imgradient(I), 'all'), mean(imgradient(I_sharp), 'all'));

%% 4) Edges: Sobel & Laplacian
h_sobel_x = fspecial('sobel');
h_sobel_y = h_sobel_x';
Gx = imfilter(I, h_sobel_x, 'replicate');
Gy = imfilter(I, h_sobel_y, 'replicate');
Gmag = hypot(Gx, Gy);

h_lap = fspecial('laplacian', 0.2);
I_lap = imfilter(I, h_lap, 'replicate');

figure; montage({mat2gray(Gx), mat2gray(Gy), mat2gray(Gmag), mat2gray(I_lap)},'Size',[1 4]);
title('Sobel Gx | Sobel Gy | Gradient magnitude | Laplacian');
saveFig(outFolder, 'fig4_edges.png');                        % [added]

%% 5) Correlation vs convolution (kernel flip)
C1 = conv2(I, h_box3, 'same');
C2 = imfilter(I, h_box3, 'conv', 'same'); % 'conv' flips internally
diff_val = max(abs(C1(:)-C2(:)));
fprintf('Max difference (conv2 vs imfilter with conv): %g\n', diff_val);
% [added] with a non-symmetric kernel, correlation and convolution differ
C3 = conv2(I, h_sobel_x, 'same');
C4 = imfilter(I, h_sobel_x, 'corr', 'same');
fprintf('Sobel kernel: max |conv - corr| = %.3f, conv = -corr: %d\n', ...
    max(abs(C3(:)-C4(:))), max(abs(C3(:)+C4(:))) < 1e-12);

%% 6) Boundary handling
I_rep = imfilter(I, h_box7, 'replicate');
I_sym = imfilter(I, h_box7, 'symmetric');
I_cir = imfilter(I, h_box7, 'circular');

figure; montage({I_rep, I_sym, I_cir},'Size',[1 3]);
title('Boundary: replicate | symmetric | circular');
saveFig(outFolder, 'fig6_boundary.png');                     % [added]

% [added] differences only near the border (kernel half-width 3)
border = true(size(I)); border(4:end-3, 4:end-3) = false;
fprintf('Max |replicate - circular|: border %.3f, interior %.3g\n', ...
    max(abs(I_rep(border)-I_cir(border))), max(abs(I_rep(~border)-I_cir(~border))));
fprintf('Max |replicate - symmetric|: border %.3f\n', max(abs(I_rep(border)-I_sym(border))));
I_zero = imfilter(I, h_box7, 0);
fprintf('Zero padding: mean of first row %.3f vs replicate %.3f\n', mean(I_zero(1,:)), mean(I_rep(1,:)));

%% 7) Reflections
% 1) Why is Gaussian preferred over large box LP?
% 2) What does separability do for computational cost?
% 3) How do boundary modes change corners/edges?
% -> Answers are in README.md.

%% Local function [added]
function saveFig(folder, fileName)
fig = gcf;
if exist('theme', 'file') || exist('theme', 'builtin')
    theme(fig, 'light');
end
exportgraphics(fig, fullfile(folder, fileName), 'Resolution', 120);
end
