%% Lab 5: Edge Detection and Segmentation
% Base code: teacher's Lab 5 script from Moodle. Lines marked [added] save
% each figure as a PNG and print numbers used in the README explanations.
% Needs the Image Processing Toolbox.

close all; clear; clc;
outFolder = fileparts(mfilename('fullpath'));   % [added]
I = im2double(rgb2gray(imread('peppers.png')));

%% 1) Basic derivative filters (Sobel, Prewitt)
edges_sobel = edge(I,'Sobel');
edges_prewitt = edge(I,'Prewitt');

figure; montage({edges_sobel, edges_prewitt},'Size',[1 2]);
title('Sobel | Prewitt edges');
saveFig(outFolder, 'fig1_sobel_prewitt.png');                % [added]

%% 2) Canny detector (multi-stage)
edges_canny = edge(I,'Canny',[0.05 0.2]);
figure; imshow(edges_canny); title('Canny edges');
saveFig(outFolder, 'fig2_canny.png');                        % [added]

%% 3) Laplacian of Gaussian (LoG)
edges_log = edge(I,'log');
figure; imshow(edges_log); title('Laplacian of Gaussian edges');
saveFig(outFolder, 'fig3_log.png');                          % [added]

% [added] compare the four edge maps
E = {edges_sobel, edges_prewitt, edges_canny, edges_log};
names = {'Sobel', 'Prewitt', 'Canny', 'LoG'};
fprintf('%-8s %10s %12s %14s\n', 'Method', 'Edge px', 'Components', 'Mean length');
for k = 1:4
    cc = bwconncomp(E{k}, 8);
    fprintf('%-8s %10d %12d %14.1f\n', names{k}, nnz(E{k}), cc.NumObjects, nnz(E{k})/cc.NumObjects);
end
% thickness: edge pixels that sit inside a full 2x2 block are on a thick line
for k = 1:4
    B = E{k};
    fprintf('%-8s pixels inside a 2x2 block of edge pixels: %.1f %%\n', names{k}, ...
        100*nnz(imerode(B, ones(2)))/nnz(B));
end
r = 120:220; c = 150:250;
figure; montage({E{1}(r,c), E{2}(r,c), E{3}(r,c), E{4}(r,c)}, 'Size', [1 4]);
title('Zoom: Sobel | Prewitt | Canny | LoG');
saveFig(outFolder, 'fig3b_zoom.png');

%% 4) Edge map -> segmentation (Otsu threshold)
level = graythresh(I); % Otsu method
BW = imbinarize(I,level);
figure; montage({I,BW},'Size',[1 2]);
title('Original | Otsu threshold binary mask');
saveFig(outFolder, 'fig4_otsu.png');                         % [added]
fprintf('Otsu level: %.3f (grey level %.0f of 255), foreground %.1f %%\n', ...
    level, 255*level, 100*mean(BW(:)));

% [added] histogram with the Otsu threshold
figure; imhist(I); hold on; xline(level, 'r', 'LineWidth', 1.5); hold off;
title(sprintf('Histogram with Otsu threshold %.3f', level));
saveFig(outFolder, 'fig4b_histogram_otsu.png');

%% 5) Label and visualize regions
[L,num] = bwlabel(BW);
RGB = label2rgb(L);
figure; imshow(RGB); title(['Labeled regions: ',num2str(num)]);
saveFig(outFolder, 'fig5_labels.png');                       % [added]
% [added] most regions are tiny specks
areas = sort(accumarray(L(L>0), 1), 'descend')';
fprintf('Regions: %d, smaller than 50 px: %d, largest areas: %s\n', num, ...
    nnz(areas < 50), mat2str(areas(1:min(5,end))));

%% 6) Reflections
% - Which operator gives the thinnest, cleanest edges?
% - Why does Canny outperform simple gradient filters?
% - How does Otsu relate to histogram-based thresholding?
% -> Answers are in README.md.

%% Local function [added]
function saveFig(folder, fileName)
fig = gcf;
if exist('theme', 'file') || exist('theme', 'builtin')
    theme(fig, 'light');
end
exportgraphics(fig, fullfile(folder, fileName), 'Resolution', 120);
end
