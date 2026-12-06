%% Lecture 03 - Convolution and Moving-Average Filtering
% A noisy discrete-time sine wave is scaled, delayed and smoothed with
% 5-point and 15-point moving-average (MA) filters. The script also
% measures how much each filter reduces the noise AND the wanted signal.
%
% Convolution:            y[n] = sum_k h[k] * x[n-k]
% L-point moving average:  h[n] = 1/L  for n = 0..L-1
% Gain at frequency w:    |H(w)| = | sin(L*w/2) / (L*sin(w/2)) |
% White-noise std after MA filter: sigma / sqrt(L)
%
% Requires base MATLAB only. Figures are saved to ./results.

clear; clc; close all;

scriptFolder  = fileparts(mfilename('fullpath'));
resultsFolder = fullfile(scriptFolder, 'results');
if ~exist(resultsFolder, 'dir')
    mkdir(resultsFolder);
end

rng(1);                                 % reproducible noise

%% Clean and noisy signals
n           = 0:100;                    % sample index
omega0      = 0.1*pi;                   % rad/sample -> period = 2*pi/omega0 = 20 samples
cleanSignal = sin(omega0*n);
noiseStd    = 0.4;
measured    = cleanSignal + noiseStd*randn(size(n));

fig = figure('Name', 'Clean and noisy signals');
plot(n, measured, 'Color', [0.6 0.6 0.6]); hold on;
plot(n, cleanSignal, 'b', 'LineWidth', 1.5); hold off;
title('Clean signal sin(0.1\pin) and noisy measurement');
xlabel('Sample index n'); ylabel('Amplitude');
legend('Noisy signal', 'Clean signal'); grid on;
saveFigure(fig, resultsFolder, 'clean_and_noisy.png');

%% Task 1 - Amplitude scaling: y[n] = 2*x[n]
scaleFactor = 2;
scaled = scaleFactor * measured;

fig = figure('Name', 'Task 1 - Scaling');
plot(n, measured, 'Color', [0.5 0.5 0.5], 'LineWidth', 1); hold on;
plot(n, scaled, 'r', 'LineWidth', 1.3); hold off;
title('Task 1: Amplitude scaling, y[n] = 2x[n]');
xlabel('Sample index n'); ylabel('Amplitude');
legend('Noisy signal x[n]', 'Scaled signal 2x[n]'); grid on;
saveFigure(fig, resultsFolder, 'signal_operations.png');

fprintf('Task 1: max|2x| / max|x| = %.2f (expected %d)\n', ...
    max(abs(scaled)) / max(abs(measured)), scaleFactor);

%% Task 2 - Delay by 5 samples: y[n] = x[n-5]
delaySamples = 5;
delayed  = [zeros(1, delaySamples), measured];   % prepend zeros -> shift right
nDelayed = 0:numel(delayed)-1;

fig = figure('Name', 'Task 2 - Delay');
plot(n, measured, 'b', 'LineWidth', 1.2); hold on;
plot(nDelayed, delayed, 'r--', 'LineWidth', 1.2); hold off;
title(sprintf('Task 2: Delay by %d samples, y[n] = x[n-%d]', ...
    delaySamples, delaySamples));
xlabel('Sample index n'); ylabel('Amplitude');
legend('Original x[n]', 'Delayed x[n-5]'); grid on;
xlim([0 40]);                            % zoom in so the shift is visible
saveFigure(fig, resultsFolder, 'signal_delay.png');

delayIsCorrect = isequal(delayed(delaySamples+1:end), measured);
fprintf('Task 2: delayed[n+5] == x[n] for all n: %d\n', delayIsCorrect);

%% Tasks 3 and 4 - 5-point and 15-point moving-average filters
h5  = ones(1, 5)  / 5;
h15 = ones(1, 15) / 15;

% 'same' returns the central part of the convolution, the same length as
% the input. This makes the filter centred (non-causal): each output
% sample is the average of samples on both sides, so there is no delay.
filtered5  = conv(measured, h5,  'same');
filtered15 = conv(measured, h15, 'same');

fig = figure('Name', 'Task 3 - 5-point MA');
plot(n, measured, 'Color', [0.6 0.6 0.6]); hold on;
plot(n, cleanSignal, 'b', 'LineWidth', 1.5);
plot(n, filtered5, 'r', 'LineWidth', 1.5); hold off;
title('Task 3: 5-point moving-average filter');
xlabel('Sample index n'); ylabel('Amplitude');
legend('Noisy signal', 'Clean signal', '5-point MA output'); grid on;
saveFigure(fig, resultsFolder, 'noise_filtering.png');

fig = figure('Name', 'Task 4 - Filter comparison');
plot(n, measured, 'Color', [0.7 0.7 0.7]); hold on;
plot(n, cleanSignal, 'b', 'LineWidth', 1.5);
plot(n, filtered5, 'r', 'LineWidth', 1.5);
plot(n, filtered15, 'k--', 'LineWidth', 1.5); hold off;
title('Task 4: 5-point vs 15-point moving average');
xlabel('Sample index n'); ylabel('Amplitude');
legend('Noisy signal', 'Clean signal', '5-point MA', '15-point MA'); grid on;
saveFigure(fig, resultsFolder, 'filter_comparison.png');

%% Quantitative comparison
% Use samples 10..89: exactly 4 signal periods, and far enough from the
% ends that the zero-padding of conv(...,'same') has no effect (L=15 needs 7).
region = (n >= 10) & (n <= 89);

signals = {measured, filtered5, filtered15};
names   = ["Noisy (no filter)"; "5-point MA"; "15-point MA"];
lengths = [1; 5; 15];

sineAmplitude = zeros(3, 1);
rmseToClean   = zeros(3, 1);
for k = 1:3
    y = signals{k};
    % Amplitude of the omega0 component (single-frequency DFT over whole periods)
    sineAmplitude(k) = 2*abs(sum(y(region) .* exp(-1j*omega0*n(region)))) / nnz(region);
    % Root-mean-square error compared with the clean signal
    rmseToClean(k) = sqrt(mean((y(region) - cleanSignal(region)).^2));
end

theoryGain     = abs(sin(lengths*omega0/2) ./ (lengths*sin(omega0/2)));
theoryNoiseStd = noiseStd ./ sqrt(lengths);

results = table(names, lengths, theoryGain, sineAmplitude, theoryNoiseStd, rmseToClean, ...
    'VariableNames', {'Filter', 'Length', 'TheoryGainAtSignal', ...
    'MeasuredSineAmplitude', 'TheoryNoiseStd', 'RMSE_vs_Clean'});
disp(results);
writetable(results, fullfile(resultsFolder, 'filter_metrics.csv'));

%% Frequency response of both filters
w = linspace(0, pi, 512);                          % rad/sample
H5  = h5  * exp(-1j * (0:4)'  * w);                % H(w) = sum h[k] e^{-jwk}
H15 = h15 * exp(-1j * (0:14)' * w);

fig = figure('Name', 'Frequency response');
plot(w/pi, abs(H5), 'r', 'LineWidth', 1.5); hold on;
plot(w/pi, abs(H15), 'k--', 'LineWidth', 1.5);
xline(omega0/pi, 'b:', 'Signal \omega_0 = 0.1\pi', 'LineWidth', 1.5);
hold off;
title('Magnitude response of the moving-average filters');
xlabel('Normalized frequency \omega/\pi'); ylabel('|H(\omega)|');
legend('5-point MA', '15-point MA', 'Location', 'northeast'); grid on;
saveFigure(fig, resultsFolder, 'frequency_response.png');

fprintf('Figures and table saved to: %s\n', resultsFolder);

%% Local function
function saveFigure(fig, folder, fileName)
% Save a figure as a PNG file at 150 dpi.
exportgraphics(fig, fullfile(folder, fileName), 'Resolution', 150);
end
