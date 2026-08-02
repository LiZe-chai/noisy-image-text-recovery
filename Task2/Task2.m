I = imread('uosmlogo.jpg')
figure;imshow(I)
ref = imread('ref.jpg')

%% Image Enhancement

% histogram equalization
he = histeq(I);  
figure;
imshow(he)
figure;
imhist(I)
figure;
imhist(he)

% Gaussian filter
gf = imgaussfilt(I, 1)
figure;
imshow(gf);

% Unsharp masking
sharpened = imsharpen(gf,Radius=3,Amount=1,threshold = 0.4)
figure;
imshow(sharpened)


%% Image segmentation
% Otsu's method
T = graythresh(gf);  
otsu = imbinarize(gf, T);
figure;
imshow(otsu);
%Adaptive threshold
T = adaptthresh(gf,0.3, 'ForegroundPolarity','dark')
at = imbinarize(gf,T);
figure;
imshow(at)
% Manual Threshold
pixels = gf(:)
T = (max(pixels) + min(pixels)) / 2 - 30;
mt = gf > T
figure;
imshow(mt);
title('Manual Threshold Segmentation');

%% Post-processing

bi_inv = imcomplement(otsu);

se = strel('square',3);

% hole -filling
hole = imfill(bi_inv,'holes');
figure;
imshow(hole);

% Dilation operation
dilated = imdilate(bi_inv,se);
figure;
imshow(dilated)

% Noise removal
nr = bwareaopen(dilated, 100)
figure;
imshow(nr)

se2 = strel('disk',1);

opened = imerode(nr, se2);
figure;
imshow(opened);

nr = bwareaopen(opened, 100)
figure;
imshow(nr)

%% binarize ref image
pixels = ref(:)
T = (max(pixels) + min(pixels)) / 2 ;
ref = ref > T
figure;
imshow(ref)
%% Confusion matrix 
refV = ref(:)
nrV = nr(:)
[C,order] = confusionmat(refV,nrV,'Order',[1,0])
labels = {'Foreground (1)', 'Background (0)'};
cc = confusionchart(C, labels);
% Positive 1 ,Negative 0
TP = C(1,1)
FN = C(1,2)
FP = C(2,1)
TN = C(2,2)

accuracy = (TP + TN) / (TP+TN+FP+FN)
precision = TP / (TP + FP)
recall = TP / (TP + FN)
fprate = FP / (FP + TN)

%% Crop Template 1
[J1,rect1] = imcrop(nr);
t1 = imcrop(nr,rect1); % The image must be manually cropped within the figure window
figure;
imshow(t1)
%% Crop Template 2
[J2,rect2] = imcrop(nr);
t2 = imcrop(nr,rect2);
figure;
imshow(t2)

%% Template matching
function [center_SSD, center_NCC, rect_SSD, rect_NCC] = matchTemplateAndShow(template, image, templateName)
    [I_SSD, I_NCC] = template_matching(template, image);

    [~, idxSSD] = max(I_SSD(:)); 
    [ySSD, xSSD] = ind2sub(size(I_SSD), idxSSD); % center point

    [~, idxNCC] = max(I_NCC(:));
    [yNCC, xNCC] = ind2sub(size(I_NCC), idxNCC); % center point

    h = size(template, 1);
    w = size(template, 2);
    
    rect_SSD = [xSSD - w/2, ySSD - h/2, w, h];
    rect_NCC = [xNCC - w/2, yNCC - h/2, w, h];

    center_SSD = [xSSD,ySSD];
    center_NCC = [xNCC,yNCC];

    figure();
    imshow(I_SSD);
    title([templateName ' - SSD Score Map']);
    figure();
    imshow(I_NCC);
    title([templateName ' - NCC Score Map']);

    figure();
    imshow(image);
    hold on;
    rectangle('Position', rect_SSD, 'EdgeColor', 'r', 'LineWidth', 2);
    plot(center_SSD(1), center_SSD(2), 'r*', 'MarkerSize', 15, 'LineWidth', 2);
    legend('SSD Box');
    title([templateName ' - SSD Detection Result']);
    hold off;

    figure();
    imshow(image);
    hold on;
    rectangle('Position', rect_NCC, 'EdgeColor', 'g', 'LineWidth', 2);
    plot(center_NCC(1), center_NCC(2), 'g*', 'MarkerSize', 15, 'LineWidth', 2);
    legend('NCC Box');
    title([templateName ' - NNC Detection Result']);
    hold off;
end

[center_SSD1, center_NCC1, rect_SSD1, rect_NCC1] = matchTemplateAndShow(t1, nr, 'Template 1');
[center_SSD2, center_NCC2, rect_SSD2, rect_NCC2] = matchTemplateAndShow(t2, nr, 'Template 2');


