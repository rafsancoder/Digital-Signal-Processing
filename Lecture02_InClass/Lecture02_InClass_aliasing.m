%% Lecture 02 In-Class - Hearing and Seeing Aliasing
% Based on the teacher's starter code. Instead of editing fs_low by hand
% four times, the experiment runs once for every required value
% (24, 16, 12 and 8 kHz) and saves one spectrum figure per value.
%
% Downsampling is done exactly as in the starter code, x(1:M:end), i.e.
% WITHOUT an anti-aliasing filter. Needs the Signal Processing Toolbox
% (periodogram).

clear;
close all;
clc;

PLAY_AUDIO = false;   % set true to listen (keep the volume LOW)
outFolder  = fileparts(mfilename('fullpath'));

%% Original signal
fs_original      = 48000;     % Original sampling frequency
signal_frequency = 7000;      % Signal frequency: 7 kHz
duration         = 2;         % Duration in seconds
amplitude        = 0.20;      % Keep the volume low

t = 0:1/fs_original:duration-1/fs_original;
x = amplitude * sin(2*pi*signal_frequency*t);

if PLAY_AUDIO
    disp('Original signal: 7 kHz');
    soundsc(x, fs_original);
    pause(duration + 1);
end

%% Run the experiment for every required fs_low
fs_list   = [24000 16000 12000 8000];
nyq       = zeros(size(fs_list));
peak      = zeros(size(fs_list));
expected  = zeros(size(fs_list));
aliasing  = strings(size(fs_list));

for k = 1:numel(fs_list)
    fs_low = fs_list(k);

    M = fs_original / fs_low;
    if mod(M,1) ~= 0
        error('Choose an fs_low value that divides 48000 exactly.');
    end

    % Downsample without an anti-aliasing filter
    x_alias = x(1:M:end);
    nyquist_frequency = fs_low / 2;
    fprintf('New sampling frequency: %.0f Hz\n', fs_low);
    fprintf('New Nyquist frequency: %.0f Hz\n', nyquist_frequency);

    if PLAY_AUDIO
        disp('Downsampled signal');
        soundsc(x_alias, fs_low);
        pause(duration + 1);
    end

    % Spectrum of the downsampled signal and its strongest frequency
    [pxx, f] = periodogram(x_alias, [], [], fs_low);
    [~, i]   = max(pxx);
    peak(k)  = f(i);
    nyq(k)   = nyquist_frequency;

    % Theory: the alias is the distance to the nearest multiple of fs_low
    expected(k) = abs(signal_frequency - round(signal_frequency/fs_low)*fs_low);
    if signal_frequency < nyquist_frequency
        aliasing(k) = "No";
    else
        aliasing(k) = "Yes";
    end
    fprintf('Observed peak: %.0f Hz (theory %.0f Hz)\n\n', peak(k), expected(k));

    % Compare the frequency spectra (starter-code figure)
    fig = figure('Color','white');

    subplot(2,1,1);
    periodogram(x, [], [], fs_original);
    xlim([0 10]);
    xline(7, '--r', 'Original: 7 kHz', 'LineWidth', 1.5);
    title('Original Signal: 7 kHz');
    grid on;

    subplot(2,1,2);
    periodogram(x_alias, [], [], fs_low);
    xlim([0 fs_low/2000]);
    xline(peak(k)/1000, '--r', sprintf('Peak: %.0f Hz', peak(k)), 'LineWidth', 1.5);
    title(['After Downsampling: f_s = ', num2str(fs_low/1000), ' kHz']);
    grid on;

    if exist('theme', 'file') || exist('theme', 'builtin')
        theme(fig, 'light');
    end
    exportgraphics(fig, fullfile(outFolder, sprintf('spectrum_%dkHz.png', fs_low/1000)), ...
        'Resolution', 150);
end

%% Results table
results = table(fs_list(:)/1000, nyq(:)/1000, peak(:), expected(:), aliasing(:), ...
    'VariableNames', {'SamplingFrequency_kHz', 'NyquistFrequency_kHz', ...
                      'ObservedPeak_Hz', 'TheoreticalPeak_Hz', 'Aliasing'});
disp(results);
writetable(results, fullfile(outFolder, 'results_table.csv'));
