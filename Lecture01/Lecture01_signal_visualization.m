%% Lecture 01 - Signal Visualization
% Generates sine waves, compares different frequencies and amplitudes,
% and shows the effect of additive random noise.
%
% Model of a sine wave:   x(t) = A * sin(2*pi*f*t)
%   A = amplitude (peak value), f = frequency in Hz, t = time in seconds
%
% Run from any folder: figures are saved next to this script. Requires base MATLAB only.

clear; clc; close all;

scriptFolder  = fileparts(mfilename('fullpath'));
resultsFolder = scriptFolder;   % PNGs are saved next to the script, as the assignment requires

rng(0);   % fixed random seed so the noisy signal is the same on every run

% A dense time axis makes the plotted curves look continuous.
% 1000 points per second is far more than needed for signals up to 10 Hz.
plotRate = 1000;                 % points per second (Hz)
duration = 1;                    % seconds
t = 0:1/plotRate:duration;       % time vector (s)

%% Task 1 - A single sine wave (A = 1, f = 5 Hz, 1 s)
amplitude = 1;
frequency = 5;                   % Hz
sineWave  = amplitude * sin(2*pi*frequency*t);

fig1 = figure('Name', 'Task 1 - Sine wave');
plot(t, sineWave, 'LineWidth', 1.5);
title('Task 1: Sine wave, A = 1, f = 5 Hz');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;
saveFigure(fig1, resultsFolder, 'task1_sine_5Hz.png');

%% Task 2 - Frequency comparison (2, 5 and 10 Hz, same amplitude)
frequencies = [2 5 10];          % Hz

fig2 = figure('Name', 'Task 2 - Frequency comparison');
layout2 = tiledlayout(numel(frequencies), 1, 'TileSpacing', 'compact');
fprintf('Task 2 - cycles completed in %.0f s:\n', duration);
for k = 1:numel(frequencies)
    f = frequencies(k);
    nexttile;
    plot(t, sin(2*pi*f*t), 'LineWidth', 1.2);
    title(sprintf('f = %d Hz  (period T = 1/f = %.3f s)', f, 1/f));
    xlabel('Time (s)');
    ylabel('Amplitude');
    ylim([-1.2 1.2]);
    grid on;
    % Number of full cycles = frequency x duration
    fprintf('  %2d Hz -> %2d cycles\n', f, f*duration);
end
title(layout2, 'Task 2: Same amplitude, different frequencies');
saveFigure(fig2, resultsFolder, 'frequency_comparison.png');

%% Task 3 - Amplitude comparison (A = 0.5, 1, 2 at f = 5 Hz)
amplitudes = [0.5 1 2];
frequency  = 5;                  % Hz

fig3 = figure('Name', 'Task 3 - Amplitude comparison');
layout3 = tiledlayout(numel(amplitudes), 1, 'TileSpacing', 'compact');
fprintf('\nTask 3 - measured peak values (f = %d Hz):\n', frequency);
for k = 1:numel(amplitudes)
    A = amplitudes(k);
    x = A * sin(2*pi*frequency*t);
    nexttile;
    plot(t, x, 'LineWidth', 1.2);
    title(sprintf('A = %.1f, f = %d Hz', A, frequency));
    xlabel('Time (s)');
    ylabel('Amplitude');
    % The same y-axis limits on every subplot, so heights can be compared
    % directly. Without this, MATLAB rescales each plot and all three
    % waves would look equally tall.
    ylim([-2.2 2.2]);
    grid on;
    fprintf('  A = %.1f -> max|x| = %.3f\n', A, max(abs(x)));
end
title(layout3, 'Task 3: Same frequency, different amplitudes');
saveFigure(fig3, resultsFolder, 'amplitude_comparison.png');

%% Task 4 - Clean signal versus noisy signal
noiseStd    = 0.3;                              % standard deviation of the noise
cleanSignal = sin(2*pi*5*t);
noise       = noiseStd * randn(size(t));        % zero-mean Gaussian noise
noisySignal = cleanSignal + noise;

% Signal-to-noise ratio (SNR) in decibels:
%   SNR = 10*log10(P_signal / P_noise)
% For a sine wave P_signal = A^2/2; for zero-mean noise P_noise = sigma^2.
snrTheory   = 10*log10((1^2/2) / noiseStd^2);
snrMeasured = 10*log10(mean(cleanSignal.^2) / mean(noise.^2));
fprintf('\nTask 4 - SNR: theory %.2f dB, measured %.2f dB\n', ...
    snrTheory, snrMeasured);

fig4 = figure('Name', 'Task 4 - Clean vs noisy');
tiledlayout(2, 1, 'TileSpacing', 'compact');

nexttile;
plot(t, cleanSignal, 'LineWidth', 1.5);
title('Clean 5 Hz sine wave');
xlabel('Time (s)'); ylabel('Amplitude');
ylim([-2 2]); grid on;

nexttile;
plot(t, noisySignal, 'Color', [0.6 0.6 0.6]);
hold on;
plot(t, cleanSignal, 'b', 'LineWidth', 1.2);
hold off;
title(sprintf('Noisy signal (noise std = %.1f, SNR = %.1f dB)', ...
    noiseStd, snrMeasured));
xlabel('Time (s)'); ylabel('Amplitude');
legend('Noisy signal', 'Clean signal (reference)', 'Location', 'northeast');
ylim([-2 2]); grid on;
saveFigure(fig4, resultsFolder, 'clean_vs_noisy_signal.png');

fprintf('\nFigures saved to: %s\n', resultsFolder);

%% Local function
function saveFigure(fig, folder, fileName)
% Save a figure as a PNG file at 150 dpi, always with a light theme
% (MATLAB Online and dark-mode desktops otherwise export black figures).
if exist('theme', 'file') || exist('theme', 'builtin')
    theme(fig, 'light');
end
exportgraphics(fig, fullfile(folder, fileName), 'Resolution', 150);
end