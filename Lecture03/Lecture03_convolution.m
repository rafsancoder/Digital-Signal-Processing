%% Lecture 03 - Discrete-Time Signal Operations and Convolution
% Follows the teacher's starter code. Figures are saved next to this
% script. Base MATLAB only.

clear;
close all;
clc;

outFolder = fileparts(mfilename('fullpath'));

% Use the same random noise each time
rng(1);

%% Create a clean discrete-time signal
n = 0:100;
clean = sin(0.1*pi*n);          % digital frequency 0.1*pi rad/sample -> period 20 samples

%% Add noise
noise = 0.4*randn(size(n));
measured = clean + noise;

%% Display the clean and noisy signals
figure;
plot(n,clean,'b','LineWidth',1.5);
hold on;
plot(n,measured,'Color',[0.6 0.6 0.6]);
grid on;
xlabel('Sample index n');
ylabel('Amplitude');
title('Clean and Noisy Signals');
legend('Clean Signal','Noisy Signal');

%% Task 1: Amplitude scaling
scaled = 2*measured;            % every sample is multiplied by 2

fig1 = figure;
plot(n, measured, 'Color', [0.5 0.5 0.5], 'LineWidth', 1);
hold on;
plot(n, scaled, 'r', 'LineWidth', 1.2);
grid on;
xlabel('Sample index n');
ylabel('Amplitude');
title('Task 1: Amplitude Scaling (scaled = 2 \times measured)');
legend('Noisy signal', 'Scaled signal (\times2)');
fprintf('Task 1: max|measured| = %.3f, max|scaled| = %.3f (ratio %.1f)\n', ...
    max(abs(measured)), max(abs(scaled)), max(abs(scaled))/max(abs(measured)));
saveFigure(fig1, outFolder, 'signal_operations.png');

%% Task 2: Signal delay
delay = 5;
delayed = [zeros(1,delay) measured];   % 5 zeros in front -> x[n-5]

n_measured = 0:length(measured)-1;
n_delayed  = 0:length(delayed)-1;

fig2 = figure;
plot(n_measured, measured, 'Color', [0.5 0.5 0.5], 'LineWidth', 1);
hold on;
plot(n_delayed, delayed, 'm--', 'LineWidth', 1.2);
grid on;
xlabel('Sample index n');
ylabel('Amplitude');
title('Task 2: Signal Delay by 5 Samples');
legend('Noisy signal x[n]', 'Delayed signal x[n-5]');
fprintf('Task 2: length %d -> %d, delayed(6:end) equals measured: %d\n', ...
    length(measured), length(delayed), isequal(delayed(delay+1:end), measured));
saveFigure(fig2, outFolder, 'signal_delay.png');

%% Task 3: Five-point moving-average filter
h5 = ones(1,5)/5;                      % impulse response h[n]
filtered5 = conv(measured,h5,'same');

fig3 = figure;
plot(n, clean, 'b', 'LineWidth', 1.5);
hold on;
plot(n, measured, 'Color', [0.6 0.6 0.6]);
plot(n, filtered5, 'r', 'LineWidth', 1.5);
grid on;
xlabel('Sample index n');
ylabel('Amplitude');
title('Task 3: Noise Filtering with a 5-Point Moving Average');
legend('Clean signal', 'Noisy signal', '5-point filtered');
saveFigure(fig3, outFolder, 'noise_filtering.png');

%% Task 4: Compare two filter lengths
h15 = ones(1,15)/15;
filtered15 = conv(measured,h15,'same');

fig4 = figure;
plot(n, clean, 'b', 'LineWidth', 1.5);
hold on;
plot(n, measured, 'Color', [0.7 0.7 0.7]);
plot(n, filtered5, 'r--', 'LineWidth', 1.5);
plot(n, filtered15, 'g-.', 'LineWidth', 2);
grid on;
xlabel('Sample index n');
ylabel('Amplitude');
title('Task 4: 5-Point vs 15-Point Moving Average');
legend('Clean signal', 'Noisy signal', '5-point filtered', '15-point filtered');
saveFigure(fig4, outFolder, 'filter_comparison.png');

%% Numbers to support the README answers
% Error against the clean signal. The first and last 7 samples are left
% out because 'same' pads with zeros there (edge effect).
k = 8:numel(n)-7;
rmsErr = @(y) sqrt(mean((y(k) - clean(k)).^2));
fprintf('\nRMS error vs clean (samples 8..94):\n');
fprintf('  noisy       %.3f\n', rmsErr(measured));
fprintf('  5-point     %.3f\n', rmsErr(filtered5));
fprintf('  15-point    %.3f\n', rmsErr(filtered15));

% Gain of an L-point moving average for a sine at w = 0.1*pi:
% |H| = |sin(L*w/2) / (L*sin(w/2))|
w = 0.1*pi;
G = @(L) abs(sin(L*w/2) / (L*sin(w/2)));
fprintf('\nTheoretical amplitude kept for the clean sine:\n');
fprintf('  5-point     %.3f\n', G(5));
fprintf('  15-point    %.3f\n', G(15));

% Check: the filter applied to the clean signal alone
fprintf('Measured peak of filtered clean sine (middle part):\n');
c5  = conv(clean,h5,'same');  c15 = conv(clean,h15,'same');
fprintf('  5-point     %.3f\n', max(abs(c5(k))));
fprintf('  15-point    %.3f\n', max(abs(c15(k))));

%% Local function
function saveFigure(fig, folder, fileName)
% Save a figure as a PNG file at 150 dpi with a light theme.
if exist('theme', 'file') || exist('theme', 'builtin')
    theme(fig, 'light');
end
exportgraphics(fig, fullfile(folder, fileName), 'Resolution', 150);
end
