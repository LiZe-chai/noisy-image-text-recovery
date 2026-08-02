%% Load the image
input = imread('noisytext.png')
ref = imread('ref.png')
imshow(input)



%% Determine the possible type of noise using different techniques
% Mean value
disp(['Mean value of the image: ',num2str(mean2(input))])
% Histogram analysis
figure;
imhist(input); title('Histogram of Input Image');

% Local Statistics
std_map = stdfilt(input);
entropy_map = entropyfilt(input);
figure;
imshow(std_map, []); title('Local Standard Deviation Map');
figure;
imshow(entropy_map,[]); title('Local Entropy Map');

% Visual Inspection at Zoomed Scale
imageViewer(input)


%% Trial-and-error using different combinations of denoising methods
% Apply a median filter for initial denoising
md = medfilt2(input);
figure;
imshow(md); title('Denoised Image using Median Filter');


% Trial 1 - Median filter + Wiener filter
mw = wiener2(md,[5,5]);
figure;
imshow(mw); title('Median filter + Wiener filter');

% Trial 2 - Median filter + Gaussian filter
mg = imgaussfilt(md,2);
figure;
imshow(mg); title('Median filter + Gaussian filter');

% Trial 3 - Median filter + Non-local means filter
mm = imnlmfilt(md);
figure;
imshow(mm); title('Median filter + Non-local means filter');





%% Image enhancement
% contrast-limited adaptive histogram equalization (CLAHE)
clahe = adapthisteq(mg,'clipLimit',0.003,'Distribution','exponential');
figure
imshow(clahe)

% sharpening
si = imsharpen(clahe,Radius=2,Amount=4,threshold = 0.1);
figure;
imshow(si); title('Sharpened Image');



% Morphological operation
se = strel('square', 2);
erosion = imerode(si,se)
figure;
imshow(erosion)

% Evaluation using psnr and ssim
psnr_val = psnr(erosion, ref);
ssim_val = ssim(erosion, ref);
fprintf('PSNR: %.4f\n', psnr_val);
fprintf('SSIM: %.4f\n', ssim_val);


%% Varying parameters
trials = {
    struct('sigma',1,'cl',0.1,'kernelS',1), 
    struct('sigma',3,'cl',0.005,'kernelS',3),
    struct('sigma',2,'cl',0.005,'kernelS',5)
};



for i = 1:3
    params = trials{i};
    fprintf('Trial %d\n', i);
  
    md = medfilt2(input);
    mg = imgaussfilt(md, params.sigma);
    figure;
    imshow(mg); title('Median filter + Gaussian filter');
    clahe = adapthisteq(mg, 'clipLimit', params.cl, 'Distribution','exponential');
    figure;
    imshow(clahe); title('CLAHE');
    si = imsharpen(clahe, 'Radius',2, 'Amount',4, 'Threshold',0.1);
    figure;
    imshow(si); title('Unsharp Masking');
    se = strel('square', params.kernelS);
    erosion = imerode(si, se);
    figure; imshow(erosion);
    title(sprintf('Trial %d\n', i));

    
    psnr_val = psnr(erosion, ref);
    ssim_val = ssim(erosion, ref);
    
    fprintf('PSNR: %.4f\n', psnr_val);
    fprintf('SSIM: %.4f\n', ssim_val);
end

