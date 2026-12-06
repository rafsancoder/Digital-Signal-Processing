%% Lecture 6 - Practical Digital Filtering (FIR vs IIR, 50 Hz hum)
% Part A: low-pass a synthetic sensor signal with an FIR (order 60) and a
%         4th-order Butterworth IIR filter, both applied with filtfilt.
% Part B: remove an added 50 Hz hum from the built-in Handel recording
%         with a narrow (49-51 Hz) and a wide (45-55 Hz) band-stop.
% Needs the Signal Processing Toolbox (fir1, butter, freqz, filtfilt).
% Figures and CSV tables are saved next to this script.

clear; clc; close all;
outFolder  = fileparts(mfilename('fullpath'));
PLAY_AUDIO = false;          % true: play hum-added and filtered audio (same gain)

fprintf('MATLAB %s\n', version);
fprintf('Signal Processing Toolbox licensed: %d\n\n', license('test', 'Signal_Toolbox'));

%% ====================== Part A: sensor signal ======================
Fs = 1000;
t = (0:1/Fs:2-1/Fs)';
rng(7);
clean = sin(2*pi*5*t) + 0.35*sin(2*pi*12*t);
noise = 0.35*sin(2*pi*50*t) + 0.20*sin(2*pi*137*t) + 0.25*randn(size(t));
x = clean + noise;

fc = 20;
bFIR = fir1(60, fc/(Fs/2), 'low');
[bIIR, aIIR] = butter(4, fc/(Fs/2), 'low');
yFIR = filtfilt(bFIR, 1, x);
yIIR = filtfilt(bIIR, aIIR, x);

%% A1: time-domain comparison, 0.2 s in the middle (away from the edges)
seg = t >= 1.0 & t < 1.2;
fig = figure('Position', [100 100 1000 450]);
plot(t(seg), x(seg), 'Color', [0.7 0.7 0.7]); hold on;
plot(t(seg), clean(seg), 'k', 'LineWidth', 2);
plot(t(seg), yFIR(seg), 'b--', 'LineWidth', 1.5);
plot(t(seg), yIIR(seg), 'r-.', 'LineWidth', 1.5); hold off;
grid on; xlabel('Time (s)'); ylabel('Amplitude');
title('Part A: sensor signal, 1.0-1.2 s');
legend('Noisy input', 'Clean reference', 'FIR output (order 60)', 'IIR output (Butterworth 4)', ...
       'Location', 'best');
saveFigure(fig, outFolder, 'A1_sensor_time.png');

%% A2: magnitude responses (single pass, and the effective |H|^2 of filtfilt)
nf = 4096;
[hF, f] = freqz(bFIR, 1, nf, Fs);
[hI, ~] = freqz(bIIR, aIIR, nf, Fs);
dB = @(h) 20*log10(max(abs(h), 1e-12));
fig = figure('Position', [100 100 1000 500]);
plot(f, dB(hF), 'b', 'LineWidth', 1.3); hold on;
plot(f, dB(hI), 'r', 'LineWidth', 1.3);
plot(f, 2*dB(hF), 'b:', 'LineWidth', 1.2);
plot(f, 2*dB(hI), 'r:', 'LineWidth', 1.2);
xline(fc, 'k--', '20 Hz cutoff');
xline([5 12], 'g-', {'5 Hz', '12 Hz'});
xline([50 137], 'm-', {'50 Hz', '137 Hz'});
hold off; grid on; xlim([0 200]); ylim([-160 5]);
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
title('Part A: low-pass magnitude responses (f_c = 20 Hz)');
legend('FIR, one pass', 'IIR, one pass', 'FIR with filtfilt (|H|^2)', 'IIR with filtfilt (|H|^2)', ...
       'Location', 'southwest');
saveFigure(fig, outFolder, 'A2_sensor_freqz.png');

%% A3: single-sided spectra and component amplitudes
[fs1, Px] = oneSided(x, Fs);
[~,   PF] = oneSided(yFIR, Fs);
[~,   PI] = oneSided(yIIR, Fs);
fig = figure('Position', [100 100 1000 500]);
semilogy(fs1, Px, 'Color', [0.6 0.6 0.6]); hold on;
semilogy(fs1, PF, 'b', 'LineWidth', 1.1);
semilogy(fs1, PI, 'r', 'LineWidth', 1.1); hold off;
xline([5 12 20 50 137], ':', {'5', '12', '20 (f_c)', '50', '137'});
grid on; xlim([0 200]); ylim([1e-6 2]);
xlabel('Frequency (Hz)'); ylabel('Amplitude (log scale)');
title('Part A: single-sided amplitude spectra');
legend('Noisy input', 'FIR output', 'IIR output', 'Location', 'northeast');
saveFigure(fig, outFolder, 'A3_sensor_spectra.png');

comps = [5 12 50 137];
trueAmp = [1 0.35 0.35 0.20];
amp = @(P, fq) P(abs(fs1 - fq) < 1e-9);
T1 = table(comps', trueAmp', arrayfun(@(q) amp(Px,q), comps)', ...
    arrayfun(@(q) amp(PF,q), comps)', arrayfun(@(q) amp(PI,q), comps)', ...
    'VariableNames', {'Freq_Hz', 'TrueAmp', 'Noisy', 'FIR', 'IIR'});
T1.FIR_dB = 20*log10(T1.FIR ./ T1.Noisy);
T1.IIR_dB = 20*log10(T1.IIR ./ T1.Noisy);
disp('Part A - amplitude at each component (2 s record, 0.5 Hz bins):');
disp(T1);
writetable(T1, fullfile(outFolder, 'A_component_amplitudes.csv'));

%% A4: RMSE against the clean reference (whole record, and without 0.1 s edges)
rmse = @(y, m) sqrt(mean((y(m) - clean(m)).^2));
all_ = true(size(t));
mid  = t >= 0.1 & t < 1.9;
edge = ~mid;
T2 = table({'Noisy input'; 'FIR (order 60)'; 'IIR (Butterworth 4)'}, ...
    [rmse(x,all_); rmse(yFIR,all_); rmse(yIIR,all_)], ...
    [rmse(x,mid);  rmse(yFIR,mid);  rmse(yIIR,mid)], ...
    [rmse(x,edge); rmse(yFIR,edge); rmse(yIIR,edge)], ...
    'VariableNames', {'Signal', 'RMSE_all', 'RMSE_middle', 'RMSE_edges'});
disp('Part A - RMSE against the clean signal:');
disp(T2);
writetable(T2, fullfile(outFolder, 'A_rmse.csv'));

% Design facts for the comparison
fprintf('FIR: %d coefficients (order 60). IIR: %d b + %d a coefficients (order 4)\n', ...
    numel(bFIR), numel(bIIR), numel(aIIR));
at = @(h, fq) dB(h(abs(f - fq) == min(abs(f - fq))));
fprintf('One-pass gain      at 20 Hz: FIR %.2f dB, IIR %.2f dB\n', at(hF,20), at(hI,20));
fprintf('One-pass gain      at 12 Hz: FIR %.2f dB, IIR %.2f dB\n', at(hF,12), at(hI,12));
fprintf('One-pass atten.    at 50 Hz: FIR %.1f dB, IIR %.1f dB\n', at(hF,50), at(hI,50));
fprintf('One-pass atten.   at 137 Hz: FIR %.1f dB, IIR %.1f dB\n', at(hF,137), at(hI,137));
gdF = grpdelay(bFIR, 1, [5 12], Fs);
gdI = grpdelay(bIIR, aIIR, [5 12], Fs);
fprintf('Causal group delay at 5/12 Hz: FIR %.1f/%.1f samples, IIR %.1f/%.1f samples (1 sample = 1 ms)\n\n', ...
    gdF(1), gdF(2), gdI(1), gdI(2));

% Edge-effect figure: first 0.15 s
segE = t < 0.15;
fig = figure('Position', [100 100 1000 400]);
plot(t(segE), clean(segE), 'k', 'LineWidth', 2); hold on;
plot(t(segE), yFIR(segE), 'b--', 'LineWidth', 1.5);
plot(t(segE), yIIR(segE), 'r-.', 'LineWidth', 1.5); hold off;
grid on; xlabel('Time (s)'); ylabel('Amplitude');
title('Part A: start of the record (edge behaviour of filtfilt)');
legend('Clean reference', 'FIR output', 'IIR output', 'Location', 'best');
saveFigure(fig, outFolder, 'A4_sensor_edges.png');

%% ====================== Part B: 50 Hz hum in audio ======================
load handel                       % provides y and Fs (8192 Hz)
FsA = Fs;
xClean = y(:);
tAudio = (0:numel(xClean)-1)'/FsA;
xHum = xClean + 0.15*sin(2*pi*50*tAudio);
fprintf('Handel: Fs = %d Hz, %.2f s, %d samples (Fs > 102 Hz: %d)\n', ...
    FsA, numel(xClean)/FsA, numel(xClean), FsA > 102);

[bN, aN] = butter(2, [49 51]/(FsA/2), 'stop');     % narrow band-stop
[bW, aW] = butter(2, [45 55]/(FsA/2), 'stop');     % wide band-stop
yN = filtfilt(bN, aN, xHum);
yW = filtfilt(bW, aW, xHum);

if PLAY_AUDIO
    g = 1/max(abs(xHum));                           % same gain for all
    sound(g*xHum, FsA);  pause(numel(xHum)/FsA + 1);
    sound(g*yN,   FsA);  pause(numel(xHum)/FsA + 1);
end

% 50 Hz amplitude, measured by correlating with sin and cos at exactly
% 50 Hz over the middle of the record (0.5 s trimmed at each end).
m = tAudio >= 0.5 & tAudio <= tAudio(end) - 0.5;
a50 = @(s) 2*abs(mean(s(m) .* exp(-1j*2*pi*50*tAudio(m))));
hum50 = [a50(xClean); a50(xHum); a50(yN); a50(yW)];
% Damage to the useful audio: error against the clean recording
errN = rms(yN(m) - xClean(m));
errW = rms(yW(m) - xClean(m));
errH = rms(xHum(m) - xClean(m));
[hN, fA] = freqz(bN, aN, 2^16, FsA);
[hW, ~]  = freqz(bW, aW, 2^16, FsA);
atA = @(h, fq) 20*log10(abs(h(abs(fA - fq) == min(abs(fA - fq)))));
T3 = table({'Clean'; 'Hum added'; 'Narrow stop 49-51 Hz'; 'Wide stop 45-55 Hz'}, ...
    hum50, 20*log10(hum50/hum50(2)), [0; errH; errN; errW], ...
    'VariableNames', {'Signal', 'Amp50Hz', 'dB_vs_hum', 'RMS_error_vs_clean'});
disp('Part B - 50 Hz amplitude (correlation method) and error vs clean:');
disp(T3);
writetable(T3, fullfile(outFolder, 'B_hum_measurement.csv'));
fprintf('Filter response (one pass) at 50 Hz: narrow %.1f dB, wide %.1f dB\n', atA(hN,50), atA(hW,50));
for fq = [45 48 52 55 60 100]
    fprintf('  at %3d Hz: narrow %6.2f dB, wide %6.2f dB\n', fq, atA(hN,fq), atA(hW,fq));
end
% How much of the clean music lies in 45-55 Hz
[fc1, Pc] = oneSided(xClean, FsA);
band = fc1 >= 45 & fc1 <= 55;
fprintf('Share of clean-music power in 45-55 Hz: %.4f %%\n', 100*sum(Pc(band).^2)/sum(Pc.^2));

% B1: waveform, short section, same axes
segA = tAudio >= 2.0 & tAudio < 2.1;
fig = figure('Position', [100 100 1000 600]);
tiledlayout(3, 1, 'TileSpacing', 'compact');
lims = [-0.9 0.9];
nexttile; plot(tAudio(segA), xClean(segA), 'k'); grid on; ylim(lims);
title('Clean Handel'); ylabel('Amplitude');
nexttile; plot(tAudio(segA), xHum(segA), 'Color', [0.85 0.4 0]); grid on; ylim(lims);
title('Hum added (0.15 \times 50 Hz)'); ylabel('Amplitude');
nexttile; plot(tAudio(segA), yN(segA), 'b'); grid on; ylim(lims);
title('After narrow band-stop 49-51 Hz'); ylabel('Amplitude'); xlabel('Time (s)');
saveFigure(fig, outFolder, 'B1_audio_waveform.png');

% B2: spectra 0-300 Hz
[~, Ph] = oneSided(xHum, FsA);
[~, PN] = oneSided(yN, FsA);
[~, PW] = oneSided(yW, FsA);
fig = figure('Position', [100 100 1000 500]);
semilogy(fc1, Ph, 'Color', [0.85 0.4 0]); hold on;
semilogy(fc1, Pc, 'k');
semilogy(fc1, PN, 'b');
semilogy(fc1, PW, 'g--'); hold off;
xline(50, 'r:', '50 Hz hum'); grid on; xlim([0 300]);
xlabel('Frequency (Hz)'); ylabel('Amplitude (log scale)');
title('Part B: spectra of clean, hum-added and filtered audio');
legend('Hum added', 'Clean', 'Narrow stop 49-51 Hz', 'Wide stop 45-55 Hz', 'Location', 'northeast');
saveFigure(fig, outFolder, 'B2_audio_spectrum.png');

% B3: spectrograms (same colour scale)
fig = figure('Position', [100 100 1000 700]);
tiledlayout(3, 1, 'TileSpacing', 'compact');
sigs = {xClean, xHum, yN}; ttl = {'Clean', 'Hum added', 'Narrow band-stop'};
for k = 1:3
    nexttile;
    [S, F, Tt] = spectrogram(sigs{k}, hann(4096), 3072, 4096, FsA);
    imagesc(Tt, F, 20*log10(abs(S) + 1e-9)); axis xy; ylim([0 400]); clim([-60 40]);
    ylabel('Frequency (Hz)'); title(ttl{k}); colorbar;
end
xlabel('Time (s)');
saveFigure(fig, outFolder, 'B3_audio_spectrogram.png');

% B4: band-stop responses near 50 Hz
fig = figure('Position', [100 100 1000 450]);
plot(fA, 20*log10(abs(hN)), 'b', 'LineWidth', 1.3); hold on;
plot(fA, 20*log10(abs(hW)), 'g--', 'LineWidth', 1.3);
plot(fA, 40*log10(abs(hN)), 'b:', 'LineWidth', 1.1); hold off;
xline(50, 'r:', '50 Hz'); grid on; xlim([20 80]); ylim([-120 3]);
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
title('Part B: band-stop responses');
legend('Narrow 49-51 Hz (one pass)', 'Wide 45-55 Hz (one pass)', 'Narrow with filtfilt (|H|^2)', ...
       'Location', 'southwest');
saveFigure(fig, outFolder, 'B4_notch_response.png');

%% Local functions
function [f, P1] = oneSided(s, fs)
% Single-sided amplitude spectrum (rectangular window, even or odd N).
N = numel(s);
Y = fft(s);
K = floor(N/2) + 1;
P1 = abs(Y(1:K))/N;
P1(2:end) = 2*P1(2:end);
if mod(N, 2) == 0, P1(end) = P1(end)/2; end
f = fs*(0:K-1)'/N;
end

function saveFigure(fig, folder, fileName)
% Save as PNG at 150 dpi with a light theme.
if exist('theme', 'file') || exist('theme', 'builtin')
    theme(fig, 'light');
end
exportgraphics(fig, fullfile(folder, fileName), 'Resolution', 150);
end
