%% Lecture 04 - Z-Transform and Sample Delays
% Follows the teacher's code for Part 1 and Part 2, then repeats Part 2
% with H(z) = 0.8 + 0.2 z^-1 (question 6). Screenshots for the README
% are saved next to this script. Base MATLAB only.

clear; clc; close all;
outFolder = fileparts(mfilename('fullpath'));

%% Part 1: A signal and its Z-transform,  X(z) = 1 + 2z^-1 + z^-2
x = [1 2 1];
n = 0:length(x)-1;

% Delay the signal by one sample
xDelayed = [0 x];
nDelayed = 0:length(xDelayed)-1;

fig1 = figure;
subplot(2,1,1);
stem(n, x, 'filled');
title('Original Signal x[n]');
xlabel('Sample n'); ylabel('Amplitude');
xlim([-0.5 3.5]); grid on;
subplot(2,1,2);
stem(nDelayed, xDelayed, 'filled');
title('One-Sample Delay x[n-1]');
xlabel('Sample n'); ylabel('Amplitude');
xlim([-0.5 3.5]); grid on;
saveFigure(fig1, outFolder, 'part1_original_and_delayed.png');

% Coefficient k of a sequence starting at n = 0 multiplies z^-k
fprintf('X(z)        = %s\n', zString(x));
fprintf('Z{x[n-1]}   = %s\n\n', zString(xDelayed));

%% Part 2: y[n] = 0.5x[n] + 0.5x[n-1],  H(z) = 0.5 + 0.5z^-1
b = [0.5 0.5];
a = 1;

% Add one zero to show the final output sample
xInput  = [x 0];
y       = filter(b, a, xInput);
nOutput = 0:length(y)-1;

fig2 = plotInOut(nOutput, xInput, y, 'Output y[n],  H(z) = 0.5 + 0.5z^{-1}');
saveFigure(fig2, outFolder, 'part2_output_05_05.png');
disp('Output samples (b = [0.5 0.5]):');
disp(y);

% Hand calculation, written out sample by sample (x[-1] = 0)
xPrev  = [0 xInput(1:end-1)];
yHand  = 0.5*xInput + 0.5*xPrev;
fprintf('Hand calculation matches filter(): %d\n\n', isequal(yHand, y));

%% Question 6: H(z) = 0.8 + 0.2z^-1
b = [0.8 0.2];
y2 = filter(b, a, xInput);

fig3 = plotInOut(nOutput, xInput, y2, 'Output y[n],  H(z) = 0.8 + 0.2z^{-1}');
saveFigure(fig3, outFolder, 'part3_output_08_02.png');
disp('Output samples (b = [0.8 0.2]):');
disp(y2);

%% Local functions
function fig = plotInOut(nOut, xIn, y, outTitle)
fig = figure;
subplot(2,1,1);
stem(nOut, xIn, 'filled');
title('Input x[n]');
xlabel('Sample n'); ylabel('Amplitude');
xlim([-0.5 3.5]); ylim([0 2.2]); grid on;
subplot(2,1,2);
stem(nOut, y, 'filled');
title(outTitle);
xlabel('Sample n'); ylabel('Amplitude');
xlim([-0.5 3.5]); ylim([0 2.2]); grid on;
end

function s = zString(c)
% Write a coefficient vector as a polynomial in z^-1.
terms = strings(0);
for k = 1:numel(c)
    if c(k) == 0, continue; end
    if k == 1
        terms(end+1) = sprintf('%g', c(k)); %#ok<AGROW>
    else
        terms(end+1) = sprintf('%gz^-%d', c(k), k-1); %#ok<AGROW>
    end
end
s = strjoin(terms, ' + ');
end

function saveFigure(fig, folder, fileName)
% Save a figure as a PNG file at 150 dpi with a light theme.
if exist('theme', 'file') || exist('theme', 'builtin')
    theme(fig, 'light');
end
exportgraphics(fig, fullfile(folder, fileName), 'Resolution', 150);
end
