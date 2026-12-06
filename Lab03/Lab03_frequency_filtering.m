%% Lab 3: Frequency-Domain Filtering with fft2
% Base code: teacher's Lab 3 script from Moodle. Lines marked [added] save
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
[M,N] = size(I);
fprintf('Image size: %d x %d\n', M, N);          % [added]

%% 1) Magnitude spectrum (log-scale)
F = fft2(I);
Fshift = fftshift(F);
S = log(1 + abs(Fshift));

figure;
subplot(1,2,1); imshow(I,[]); title('Image');
subplot(1,2,2); imshow(S,[]); title('Log-magnitude spectrum (centered)');
saveFig(outFolder, 'fig1_spectrum.png');                     % [added]

% [added] without fftshift the DC term sits in the corner
figure;
subplot(1,2,1); imshow(log(1+abs(F)),[]); title('Without fftshift (DC at corner)');
subplot(1,2,2); imshow(S,[]); title('With fftshift (DC at centre)');
saveFig(outFolder, 'fig1b_fftshift.png');
[~, iMax] = max(abs(Fshift(:))); [r, c] = ind2sub(size(Fshift), iMax);
fprintf('Largest coefficient after fftshift at (%d, %d), expected (%d, %d)\n', ...
    r, c, floor(M/2)+1, floor(N/2)+1);

%% 2) Ideal & Gaussian Low-pass in frequency
[u,v] = meshgrid( (-floor(N/2)) : (ceil(N/2)-1), (-floor(M/2)) : (ceil(M/2)-1) );
D = sqrt(u.^2 + v.^2);

D0 = 40; % cutoff radius
H_ideal_LP = double(D <= D0); % ideal circular LP
sigma = 20;
H_gauss_LP = exp(-(D.^2) / (2*sigma^2));

% [added] show the two masks
figure;
subplot(1,2,1); imshow(H_ideal_LP); title(sprintf('Ideal LP, D_0 = %d', D0));
subplot(1,2,2); imshow(H_gauss_LP); title(sprintf('Gaussian LP, \\sigma = %d', sigma));
saveFig(outFolder, 'fig2_masks.png');

%% 3) Apply LP filters in frequency domain
G_ideal = ifft2( ifftshift( H_ideal_LP .* Fshift ) );
G_gauss = ifft2( ifftshift( H_gauss_LP .* Fshift ) );

figure; montage({I, real(G_ideal), real(G_gauss)}, 'Size', [1 3]);
title('Original | Ideal LP | Gaussian LP (ringing vs smooth)');
saveFig(outFolder, 'fig3_lowpass.png');                      % [added]

% [added] ringing: impulse response of each mask (centre row)
h_ideal = real(fftshift(ifft2(ifftshift(H_ideal_LP))));
h_gauss = real(fftshift(ifft2(ifftshift(H_gauss_LP))));
rc = floor(M/2)+1; cc = floor(N/2)+1; span = cc-40:cc+40;
figure; plot(span-cc, h_ideal(rc,span)/max(h_ideal(:)), '-o', ...
    span-cc, h_gauss(rc,span)/max(h_gauss(:)), '-s', 'MarkerSize', 3); grid on;
xlabel('Pixel offset'); ylabel('Normalized h'); legend('Ideal LP', 'Gaussian LP');
title('Spatial impulse response (centre row)');
saveFig(outFolder, 'fig3b_impulse_responses.png');
fprintf('Most negative lobe of impulse response: ideal %.3f, Gaussian %.2g (relative to peak)\n', ...
    min(h_ideal(:))/max(h_ideal(:)), min(h_gauss(:))/max(h_gauss(:)));
% overshoot next to a strong edge: 1D step through the ideal LP
step = [zeros(1,256) ones(1,256)];
Hs = double(abs((-256:255)) <= 40);
ys = real(ifft(ifftshift(Hs).*fft(step)));
fprintf('Step through ideal LP (cutoff 40 of 512): overshoot %.1f %%\n', 100*(max(ys)-1));

%% 4) High-pass via complement
H_gauss_HP = 1 - H_gauss_LP;
G_hp = real( ifft2( ifftshift( H_gauss_HP .* Fshift ) ) );
G_hp = mat2gray(G_hp);

figure; montage({I, G_hp}, 'Size', [1 2]);
title('Original | Gaussian High-pass result');
saveFig(outFolder, 'fig4_highpass.png');                     % [added]

%% 5) Compare spatial vs frequency-domain Gaussian LP
g1d = fspecial('gaussian',[1 7], 1.2);
I_spatial_gauss = imfilter(I, g1d'*g1d, 'replicate');

figure; montage({I_spatial_gauss, real(G_gauss)}, 'Size', [1 2]);
title('Spatial Gaussian LP | Frequency-domain Gaussian LP');
saveFig(outFolder, 'fig5_spatial_vs_freq.png');              % [added]

% [added] The two filters above are not the same width. A Gaussian with
% sigma_f frequency bins equals a spatial Gaussian with sigma = M/(2*pi*sigma_f)
% (rows) and N/(2*pi*sigma_f) (columns).
fprintf('RMS difference, teacher settings: %.4f\n', rms(I_spatial_gauss(:) - real(G_gauss(:))));
sy = M/(2*pi*sigma); sx = N/(2*pi*sigma);
fprintf('Spatial sigma equal to sigma_f = %d: %.2f px (rows), %.2f px (columns)\n', sigma, sy, sx);
gy = fspecial('gaussian', [2*ceil(4*sy)+1 1], sy);
gx = fspecial('gaussian', [1 2*ceil(4*sx)+1], sx);
I_spatial_match = imfilter(I, gy*gx, 'circular');   % circular = what the DFT assumes
fprintf('RMS difference, matched sigma + circular boundary: %.2g\n', ...
    rms(I_spatial_match(:) - real(G_gauss(:))));
figure; montage({I_spatial_match, real(G_gauss)}, 'Size', [1 2]);
title(sprintf('Spatial Gaussian, \\sigma = %.1f x %.1f px | Frequency-domain Gaussian, \\sigma_f = %d', sy, sx, sigma));
saveFig(outFolder, 'fig5b_matched.png');

% [added] cost: spatial vs FFT filtering for small and large kernels
for ks = [7 63]
    h = fspecial('gaussian', ks, ks/6);
    tic; for r = 1:3, A = imfilter(I, h, 'circular'); end; ts = toc/3;
    tic; for r = 1:3, B = real(ifft2(fft2(I).*fft2(h, M, N))); end; tf = toc/3;
    fprintf('Kernel %2dx%-2d: spatial %.1f ms, FFT %.1f ms\n', ks, ks, 1000*ts, 1000*tf);
end

%% 6) Reflections
% 1) Why does ideal LP cause ringing (Gibbs phenomenon)?
% 2) What does fftshift do visually?
% 3) When is frequency-domain filtering computationally preferable?
% -> Answers are in README.md.

%% Local function [added]
function saveFig(folder, fileName)
fig = gcf;
if exist('theme', 'file') || exist('theme', 'builtin')
    theme(fig, 'light');
end
exportgraphics(fig, fullfile(folder, fileName), 'Resolution', 120);
end
