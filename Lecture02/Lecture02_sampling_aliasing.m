%% Lecture 02 - Sampling and Aliasing of a 10 Hz Sine Wave
% A 10 Hz sine wave is sampled at 15, 20, 25, 50 and 100 Hz. For each
% rate the script checks the Nyquist criterion, counts samples per cycle
% and computes the frequency the samples appear to have (alias).
%
% Nyquist criterion:   fs > 2 * fmax
% Apparent frequency:  fa = | f - k*fs |,  k = round(f / fs)
%   (the sampled signal is indistinguishable from a sine at fa)
%
% Requires base MATLAB only. Figures are saved next to this script.

clear; clc; close all;

scriptFolder  = fileparts(mfilename('fullpath'));
resultsFolder = scriptFolder;   % PNGs are saved next to the script, as the assignment requires

%% Original ("analog") signal
signalFreq = 10;                          % Hz
duration   = 1;                           % s
tDense     = 0:1e-4:duration;             % fine time grid that approximates continuous time
xDense     = sin(2*pi*signalFreq*tDense);

fig = figure('Name', 'Original signal');
plot(tDense, xDense, 'LineWidth', 1.5);
title('Original 10 Hz sine wave');
xlabel('Time (s)'); ylabel('Amplitude');
legend('x(t) = sin(2\pi\cdot10\cdott)');
grid on;
saveFigure(fig, resultsFolder, 'original_signal.png');

%% Sample at each rate
samplingRates = [15 20 25 50 100];        % Hz
nyquistRate   = 2 * signalFreq;           % 20 Hz

numRates        = numel(samplingRates);
samplesPerCycle = zeros(numRates, 1);
apparentFreq    = zeros(numRates, 1);
maxAbsSample    = zeros(numRates, 1);
meetsNyquist    = strings(numRates, 1);

figAll = figure('Name', 'All sampling rates', 'Position', [100 100 900 900]);
layoutAll = tiledlayout(figAll, numRates, 1, 'TileSpacing', 'compact');

for k = 1:numRates
    fs = samplingRates(k);
    ts = 0:1/fs:duration;                 % sampling instants n/fs
    xs = sin(2*pi*signalFreq*ts);         % sampled values x[n] = x(n/fs)

    % Nearest multiple of fs gives the alias that the samples represent
    m = round(signalFreq / fs);
    aliasSigned     = signalFreq - m*fs;  % sign keeps the phase correct
    apparentFreq(k) = abs(aliasSigned);
    samplesPerCycle(k) = fs / signalFreq;
    maxAbsSample(k)    = max(abs(xs));

    if fs > nyquistRate
        meetsNyquist(k) = "Yes";
    elseif fs == nyquistRate
        meetsNyquist(k) = "Boundary (fs = 2f)";
    else
        meetsNyquist(k) = "No - aliasing";
    end

    % Draw the individual figure and the same plot in the overview figure
    figOne = figure('Name', sprintf('Sampling at %d Hz', fs));
    plotSampling(gca, tDense, xDense, ts, xs, aliasSigned, fs, signalFreq);
    saveFigure(figOne, resultsFolder, sprintf('sampling_%dHz.png', fs));

    plotSampling(nexttile(layoutAll), tDense, xDense, ts, xs, ...
                 aliasSigned, fs, signalFreq);
end
title(layoutAll, 'Sampling a 10 Hz sine wave at different rates');
saveFigure(figAll, resultsFolder, 'sampling_overview.png');

%% Summary table
SamplingRate_Hz = samplingRates(:);
summary = table(SamplingRate_Hz, meetsNyquist, samplesPerCycle, ...
                apparentFreq, maxAbsSample, ...
    'VariableNames', {'SamplingRate_Hz', 'NyquistSatisfied', ...
                      'SamplesPerCycle', 'ApparentFreq_Hz', 'MaxAbsSample'});
disp('Sampling summary (signal frequency = 10 Hz, Nyquist rate = 20 Hz):');
disp(summary);
writetable(summary, fullfile(resultsFolder, 'sampling_summary.csv'));

% At fs = 20 Hz every sample is sin(2*pi*10*n/20) = sin(pi*n) = 0, so the
% samples contain no information about the amplitude of the signal.
fprintf('Largest |sample| at 20 Hz: %.2e (zero apart from rounding)\n', ...
    maxAbsSample(samplingRates == 20));
fprintf('Figures and table saved to: %s\n', resultsFolder);

%% Local functions
function plotSampling(ax, tDense, xDense, ts, xs, aliasSigned, fs, f)
% Plot the original signal, the samples and (if aliasing) the alias sine.
plot(ax, tDense, xDense, 'Color', [0.2 0.4 0.8], 'LineWidth', 1.2);
hold(ax, 'on');
stem(ax, ts, xs, 'filled', 'Color', [0.85 0.2 0.1], 'MarkerSize', 4);
legendText = {'Original 10 Hz', sprintf('Samples (fs = %d Hz)', fs)};
if abs(aliasSigned) < f
    % The alias sine passes exactly through the same sample points
    plot(ax, tDense, sin(2*pi*aliasSigned*tDense), '--', ...
         'Color', [0.1 0.6 0.2], 'LineWidth', 1.2);
    legendText{end+1} = sprintf('Alias at %g Hz', abs(aliasSigned));
end
hold(ax, 'off');
title(ax, sprintf('fs = %d Hz  (%.1f samples per cycle)', fs, fs/f));
xlabel(ax, 'Time (s)');
ylabel(ax, 'Amplitude');
ylim(ax, [-1.3 1.3]);
legend(ax, legendText, 'Location', 'eastoutside');
grid(ax, 'on');
end

%% Local function
function saveFigure(fig, folder, fileName)
% Save a figure as a PNG file at 150 dpi, always with a light theme
% (MATLAB Online and dark-mode desktops otherwise export black figures).
if exist('theme', 'file') || exist('theme', 'builtin')
    theme(fig, 'light');
end
exportgraphics(fig, fullfile(folder, fileName), 'Resolution', 150);
end