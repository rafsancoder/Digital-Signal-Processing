%% Lecture 02 - In-Class: Audio Sampling and Aliasing
% A 7 kHz tone is sampled at 24, 16, 12 and 8 kHz. For each rate the
% script computes the amplitude spectrum with the FFT, finds the peak
% frequency and compares it with the theoretical alias frequency.
%
% Nyquist frequency:   fN = fs / 2   (highest frequency that can be represented)
% Apparent frequency:  fa = | f0 - k*fs |,  k = round(f0 / fs)
%
% Set playAudio = true to listen to each sampled tone (needs speakers).
% Requires base MATLAB only. Figures and a CSV table are saved to ./results.

clear; clc; close all;

scriptFolder  = fileparts(mfilename('fullpath'));
resultsFolder = fullfile(scriptFolder, 'results');
if ~exist(resultsFolder, 'dir')
    mkdir(resultsFolder);
end

playAudio = false;            % change to true to hear the aliased tones

toneFreq      = 7000;         % Hz, frequency of the original tone
duration      = 0.5;          % s
samplingRates = [24000 16000 12000 8000];   % Hz

numRates      = numel(samplingRates);
nyquistFreq   = samplingRates(:) / 2;
expectedFreq  = zeros(numRates, 1);
measuredPeak  = zeros(numRates, 1);
aliasingFlag  = strings(numRates, 1);

figAll = figure('Name', 'Spectra overview', 'Position', [100 100 900 900]);
layoutAll = tiledlayout(figAll, numRates, 1, 'TileSpacing', 'compact');

for k = 1:numRates
    fs = samplingRates(k);
    n  = 0:round(fs*duration)-1;          % sample indices
    x  = sin(2*pi*toneFreq*n/fs);         % sampled tone x[n] = sin(2*pi*f0*n/fs)

    % ---- Theory ----
    m = round(toneFreq / fs);
    expectedFreq(k) = abs(toneFreq - m*fs);
    if toneFreq < nyquistFreq(k)
        aliasingFlag(k) = "No";
    else
        aliasingFlag(k) = "Yes";
    end

    % ---- One-sided amplitude spectrum ----
    N = numel(x);
    % Hann window written out by hand (hann() needs the Signal Processing Toolbox)
    hannWindow = 0.5 - 0.5*cos(2*pi*(0:N-1)/(N-1));   % reduces spectral leakage
    X        = fft(x .* hannWindow);
    numBins  = floor(N/2) + 1;                     % bins from 0 Hz up to fs/2
    freqAxis = (0:numBins-1) * fs / N;             % frequency of each bin (Hz)
    % Divide by the window sum so a sine of amplitude 1 gives a peak of about 1
    amplitudeSpectrum = 2 * abs(X(1:numBins)) / sum(hannWindow);

    [~, peakIndex]  = max(amplitudeSpectrum);
    measuredPeak(k) = freqAxis(peakIndex);

    fprintf('fs = %5d Hz | Nyquist = %5d Hz | expected %5d Hz | measured peak %7.1f Hz\n', ...
        fs, nyquistFreq(k), expectedFreq(k), measuredPeak(k));

    % ---- Figure for this sampling rate ----
    figOne = figure('Name', sprintf('Sampling at %d kHz', fs/1000));
    plotSpectrum(gca, freqAxis, amplitudeSpectrum, fs, toneFreq, measuredPeak(k));
    saveFigure(figOne, resultsFolder, sprintf('sampling_%dkHz.png', fs/1000));

    plotSpectrum(nexttile(layoutAll), freqAxis, amplitudeSpectrum, fs, ...
                 toneFreq, measuredPeak(k));

    if playAudio
        fprintf('  Playing tone sampled at %d Hz ...\n', fs);
        sound(0.3 * x, fs);               % 0.3 keeps the volume comfortable
        pause(duration + 0.5);
    end
end
title(layoutAll, 'Spectrum of a 7 kHz tone at different sampling rates');
saveFigure(figAll, resultsFolder, 'spectra_overview.png');

%% Summary table and automatic check
SamplingRate_Hz = samplingRates(:);
summary = table(SamplingRate_Hz, nyquistFreq, expectedFreq, measuredPeak, aliasingFlag, ...
    'VariableNames', {'SamplingRate_Hz', 'NyquistFreq_Hz', ...
                      'ExpectedPeak_Hz', 'MeasuredPeak_Hz', 'Aliasing'});
disp(summary);
writetable(summary, fullfile(resultsFolder, 'aliasing_summary.csv'));

% The frequency resolution is fs/N = 1/duration = 2 Hz, so the measured
% peak should equal the expected value to within one bin.
binWidth = 1 / duration;
if all(abs(measuredPeak - expectedFreq) <= binWidth)
    disp('CHECK PASSED: every measured peak matches the theoretical alias frequency.');
else
    disp('CHECK FAILED: at least one measured peak differs from theory.');
end

%% Local functions
function plotSpectrum(ax, freqAxis, amplitudeSpectrum, fs, toneFreq, peakFreq)
% Plot the one-sided spectrum in kHz and mark the Nyquist frequency.
plot(ax, freqAxis/1000, amplitudeSpectrum, 'LineWidth', 1.2);
hold(ax, 'on');
xline(ax, fs/2/1000, 'r--', 'Nyquist f_s/2', 'LineWidth', 1.2, ...
      'LabelVerticalAlignment', 'middle');
plot(ax, peakFreq/1000, max(amplitudeSpectrum), 'kv', 'MarkerFaceColor', 'k');
hold(ax, 'off');
title(ax, sprintf('7 kHz tone sampled at %g kHz: peak at %.1f kHz', ...
      fs/1000, peakFreq/1000));
xlabel(ax, 'Frequency (kHz)');
ylabel(ax, 'Amplitude');
xlim(ax, [0 12]);                % same axis on every plot for comparison
ylim(ax, [0 1.2]);
grid(ax, 'on');
if peakFreq ~= toneFreq
    legend(ax, 'Spectrum', 'Nyquist frequency', 'Aliased peak', 'Location', 'northeast');
else
    legend(ax, 'Spectrum', 'Nyquist frequency', 'Peak (correct)', 'Location', 'northeast');
end
end

function saveFigure(fig, folder, fileName)
% Save a figure as a PNG file at 150 dpi.
exportgraphics(fig, fullfile(folder, fileName), 'Resolution', 150);
end
