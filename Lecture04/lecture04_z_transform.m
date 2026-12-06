%% Lecture 04 - Discrete-Time Signals and the Z-Transform
% Part 1: x[n] = [1 2 1], its Z-transform, and a one-sample delay.
% Part 2: FIR filter y[n] = 0.5x[n] + 0.5x[n-1],  H(z) = 0.5 + 0.5z^-1
% Part 3: modified filter H(z) = 0.8 + 0.2z^-1
%
% Z-transform of a finite sequence:  X(z) = sum_n x[n] z^-n
% Delay property:                    x[n-1]  <->  z^-1 X(z)
%
% A finite sequence is stored as a coefficient vector in powers of z^-1:
%   [1 2 1]  means  1 + 2z^-1 + 1z^-2
% so multiplying two Z-transforms is the same as convolving the vectors.
%
% Requires base MATLAB only. Figures are saved to ./results.

clear; clc; close all;

scriptFolder  = fileparts(mfilename('fullpath'));
resultsFolder = fullfile(scriptFolder, 'results');
if ~exist(resultsFolder, 'dir')
    mkdir(resultsFolder);
end

tolerance = 1e-12;   % allowed rounding error when comparing with hand calculations

%% Part 1 - Signal, Z-transform and one-sample delay
x = [1 2 1];
n = 0:numel(x)-1;

fprintf('X(z)        = %s\n', zPolyString(x));

% Delay = multiply X(z) by z^-1 = coefficient vector [0 1]
delayOperator = [0 1];
xDelayed = conv(delayOperator, x);            % gives [0 1 2 1]
nDelayed = 0:numel(xDelayed)-1;
fprintf('z^-1 X(z)   = %s\n', zPolyString(xDelayed));

checkResult('Delayed signal equals [0 1 2 1]', xDelayed, [0 1 2 1], tolerance);

fig = figure('Name', 'Part 1 - Original and delayed');
tiledlayout(2, 1, 'TileSpacing', 'compact');
nexttile;
stem(n, x, 'filled', 'LineWidth', 1.5);
title('Original signal x[n] = [1, 2, 1],   X(z) = 1 + 2z^{-1} + z^{-2}');
xlabel('Sample index n'); ylabel('Amplitude');
xlim([-0.5 3.5]); ylim([0 2.5]); grid on;
nexttile;
stem(nDelayed, xDelayed, 'filled', 'LineWidth', 1.5, 'Color', [0.85 0.33 0.1]);
title('Delayed signal x[n-1] = [0, 1, 2, 1],   z^{-1}X(z) = z^{-1} + 2z^{-2} + z^{-3}');
xlabel('Sample index n'); ylabel('Amplitude');
xlim([-0.5 3.5]); ylim([0 2.5]); grid on;
saveFigure(fig, resultsFolder, 'original_delayed.png');

%% Part 2 - FIR filter H(z) = 0.5 + 0.5z^-1
% filter(b, a, x) implements a[1]y[n] = b[1]x[n] + b[2]x[n-1] + ...
% b holds the coefficients of z^0, z^-1, ... ; a = 1 means no feedback.
b1 = [0.5 0.5];
a  = 1;

% Append one zero so the output includes the last sample y[3],
% which depends on x[2] through the delayed term.
xInput  = [x 0];
nOutput = 0:numel(xInput)-1;
y1 = filter(b1, a, xInput);

% Hand calculation: y[n] = 0.5x[n] + 0.5x[n-1], with x[-1] = 0 and x[3] = 0
y1Hand = [0.5*1 + 0.5*0, 0.5*2 + 0.5*1, 0.5*1 + 0.5*2, 0.5*0 + 0.5*1];
fprintf('\nPart 2 output y[n]   (MATLAB): %s\n', mat2str(y1, 4));
fprintf('Part 2 output y[n]   (hand)  : %s\n', mat2str(y1Hand, 4));
checkResult('filter() matches hand calculation (0.5/0.5)', y1, y1Hand, tolerance);
% Y(z) = H(z)X(z): the product of the polynomials is their convolution
checkResult('filter() matches conv(b, x)        (0.5/0.5)', y1, conv(b1, x), tolerance);

%% Part 3 - Modified filter H(z) = 0.8 + 0.2z^-1
b2 = [0.8 0.2];
y2 = filter(b2, a, xInput);
y2Hand = [0.8*1 + 0.2*0, 0.8*2 + 0.2*1, 0.8*1 + 0.2*2, 0.8*0 + 0.2*1];
fprintf('\nPart 3 output y[n]   (MATLAB): %s\n', mat2str(y2, 4));
fprintf('Part 3 output y[n]   (hand)  : %s\n', mat2str(y2Hand, 4));
checkResult('filter() matches hand calculation (0.8/0.2)', y2, y2Hand, tolerance);

%% Figures for Parts 2 and 3
fig = figure('Name', 'Part 2 - 50/50 filter');
plotInputOutput(nOutput, xInput, y1, 'Output y[n], H(z) = 0.5 + 0.5z^{-1}');
saveFigure(fig, resultsFolder, 'output_50_50.png');

fig = figure('Name', 'Part 3 - 80/20 filter');
plotInputOutput(nOutput, xInput, y2, 'Output y[n], H(z) = 0.8 + 0.2z^{-1}');
saveFigure(fig, resultsFolder, 'output_80_20.png');

fig = figure('Name', 'Filter comparison');
offset = 0.12;                                   % shift stems so they do not overlap
stem(nOutput - offset, y1, 'filled', 'LineWidth', 1.5); hold on;
stem(nOutput + offset, y2, 'filled', 'LineWidth', 1.5); hold off;
title('Output comparison: 50/50 vs 80/20 filter');
xlabel('Sample index n'); ylabel('Amplitude');
legend('H(z) = 0.5 + 0.5z^{-1}', 'H(z) = 0.8 + 0.2z^{-1}');
xlim([-0.5 3.5]); ylim([0 2.2]); grid on;
saveFigure(fig, resultsFolder, 'output_comparison.png');

fprintf('\nFigures saved to: %s\n', resultsFolder);

%% Local functions
function plotInputOutput(nOutput, xInput, y, outputTitle)
% Stem plots of the input (top) and the filter output (bottom).
tiledlayout(2, 1, 'TileSpacing', 'compact');
nexttile;
stem(nOutput, xInput, 'filled', 'LineWidth', 1.5);
title('Input x[n]');
xlabel('Sample index n'); ylabel('Amplitude');
xlim([-0.5 3.5]); ylim([0 2.2]); grid on;
nexttile;
stem(nOutput, y, 'filled', 'LineWidth', 1.5, 'Color', [0.85 0.33 0.1]);
title(outputTitle);
xlabel('Sample index n'); ylabel('Amplitude');
xlim([-0.5 3.5]); ylim([0 2.2]); grid on;
end

function checkResult(description, actual, expected, tolerance)
% Print PASS/FAIL for a numerical comparison.
if numel(actual) == numel(expected) && all(abs(actual - expected) <= tolerance)
    fprintf('  PASS  %s\n', description);
else
    fprintf('  FAIL  %s\n', description);
end
end

function polyText = zPolyString(coefficients)
% Write a coefficient vector as a polynomial in z^-1, e.g. "1 + 2z^-1 + 1z^-2".
terms = strings(0);
for k = 1:numel(coefficients)
    c = coefficients(k);
    if c == 0
        continue
    end
    if k == 1
        terms(end+1) = sprintf('%g', c); %#ok<AGROW>
    else
        terms(end+1) = sprintf('%gz^-%d', c, k-1); %#ok<AGROW>
    end
end
polyText = strjoin(terms, ' + ');
end

function saveFigure(fig, folder, fileName)
% Save a figure as a PNG file at 150 dpi.
exportgraphics(fig, fullfile(folder, fileName), 'Resolution', 150);
end
