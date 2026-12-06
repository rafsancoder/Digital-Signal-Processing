%% Lecture 6 In-class - Inspect and filter a WAV file
% File: 06_speech_noise_0dB.wav from the course audio package
% (Audio_Course_Student_Package.zip, data/demo). Speech (Whisper test clip
% jfk.flac, MIT licence) plus seeded white noise at 0 dB SNR.
% The clean version 05_speech.wav is used only to MEASURE the result.
%
% Put both WAV files in the "audio" folder next to this script, or change
% audioFolder below. Needs the Signal Processing Toolbox.

clear; clc; close all;
outFolder   = fileparts(mfilename('fullpath'));
audioFolder = fullfile(outFolder, 'audio');
PLAY_AUDIO  = false;            % true: play original and filtered at the same gain

noisyFile = fullfile(audioFolder, '06_speech_noise_0dB.wav');
cleanFile = fullfile(audioFolder, '05_speech.wav');

%% 1. Load and inspect
[x, fs] = audioread(noisyFile);
info = audioinfo(noisyFile);
fprintf('File: %s\n', info.Filename);
fprintf('Sample rate: %d Hz, duration: %.2f s, channels: %d, bits: %d\n', ...
    fs, info.Duration, info.NumChannels, info.BitsPerSample);
x = mean(x, 2);                 % mono (already mono here)
t = (0:numel(x)-1)'/fs;

% Average spectrum (Welch) to see where speech and noise are
[Pxx, fw] = pwelch(x, hann(1024), 512, 1024, fs);
[c, fsC] = audioread(cleanFile);  c = mean(c, 2);
assert(fsC == fs && numel(c) == numel(x), 'Clean and noisy files must match.');
[Pcc, ~] = pwelch(c, hann(1024), 512, 1024, fs);

fig = figure('Position', [100 100 1000 700]);
tiledlayout(2, 1, 'TileSpacing', 'compact');
nexttile;
seg = t >= 1.0 & t < 3.0;
plot(t(seg), x(seg)); grid on; ylim([-1 1]);
xlabel('Time (s)'); ylabel('Amplitude'); title('Inspection: noisy recording, 1-3 s');
nexttile;
plot(fw, 10*log10(Pxx), 'Color', [0.85 0.4 0]); hold on;
plot(fw, 10*log10(Pcc), 'k'); hold off; grid on;
xlabel('Frequency (Hz)'); ylabel('Power/frequency (dB/Hz)');
title('Average spectrum (Welch)');
legend('Noisy recording', 'Clean reference (05\_speech.wav)', 'Location', 'northeast');
saveFigure(fig, outFolder, 'inspection.png');

% Where is the speech energy?
cumC = cumsum(Pcc)/sum(Pcc);
fprintf('Clean speech power below 1 kHz: %.1f %%, below 3.4 kHz: %.1f %%, below 4 kHz: %.1f %%\n', ...
    100*interp1(fw, cumC, 1000), 100*interp1(fw, cumC, 3400), 100*interp1(fw, cumC, 4000));
% The noisy file = g*(speech + noise), so scale the clean spectrum by g^2
% before subtracting it (noise is independent of speech).
g = (x'*c)/(c'*c);
noiseP = max(Pxx - g^2*Pcc, 0);
fprintf('Common gain of the noisy file: %.3f\n', g);
fprintf('Share of noise power above 3.4 kHz (flat noise expected 57.5 %%): %.1f %%\n', ...
    100*sum(noiseP(fw > 3400))/sum(noiseP));

%% 2. Unwanted component: broadband hiss -> low-pass filter
fc = 3400;                     % Hz, upper edge of the telephone speech band
[b, a] = butter(6, fc/(fs/2), 'low');
y = filtfilt(b, a, x);         % offline, zero phase

% Objective check against the clean reference. The noisy file was scaled
% by a common gain, so the best-fitting scale of the clean signal is used
% (scale-invariant SNR).
snr = @(s) siSNR(s, c);
fprintf('\nSNR vs clean speech: original %.2f dB, filtered %.2f dB (gain %.2f dB)\n', ...
    snr(x), snr(y), snr(y) - snr(x));
cf = filtfilt(b, a, c);
fprintf('Clean speech power removed by the filter itself: %.1f %%\n', ...
    100*(1 - sum(cf.^2)/sum(c.^2)));
for fcTry = [2000 2500 3400 4000 5000]
    [bt, at] = butter(6, fcTry/(fs/2), 'low');
    fprintf('  cutoff %4d Hz: SNR %.2f dB\n', fcTry, snr(filtfilt(bt, at, x)));
end

%% 3. Compare: same scales for both
if PLAY_AUDIO
    g = 1/max(abs(x));
    sound(g*x, fs);  pause(numel(x)/fs + 1);
    sound(g*y, fs);
end

fig = figure('Position', [100 100 1100 800]);
tiledlayout(3, 2, 'TileSpacing', 'compact');
nexttile([1 2]);
plot(t(seg), x(seg), 'Color', [0.75 0.75 0.75]); hold on;
plot(t(seg), y(seg), 'b'); hold off; grid on; ylim([-1 1]);
xlabel('Time (s)'); ylabel('Amplitude');
title(sprintf('Waveform, 1-3 s: original vs low-pass %d Hz (Butterworth 6, filtfilt)', fc));
legend('Original (noisy)', 'Filtered', 'Location', 'northeast');
sigs = {x, y}; names = {'Original (noisy)', sprintf('Filtered, low-pass %d Hz', fc)};
for k = 1:2
    nexttile([2 1]);
    [S, F, T] = spectrogram(sigs{k}, hann(512), 384, 512, fs);
    imagesc(T, F/1000, 20*log10(abs(S) + 1e-9)); axis xy;
    clim([-80 20]); colorbar;
    xlabel('Time (s)'); ylabel('Frequency (kHz)'); title(names{k});
    yline(fc/1000, 'w--', sprintf('%d Hz', fc));
end
saveFigure(fig, outFolder, 'original_vs_filtered.png');

%% Local functions
function d = siSNR(s, ref)
% Scale-invariant SNR of s against the reference signal ref (dB).
alpha = (s'*ref)/(ref'*ref);
target = alpha*ref;
d = 10*log10(sum(target.^2)/sum((s - target).^2));
end

function saveFigure(fig, folder, fileName)
% Save as PNG at 150 dpi with a light theme.
if exist('theme', 'file') || exist('theme', 'builtin')
    theme(fig, 'light');
end
exportgraphics(fig, fullfile(folder, fileName), 'Resolution', 150);
end
