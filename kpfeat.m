function [ftDescs,ftLocs] = kpfeat(img,keypoints)
% KPFEAT Creates feature descriptors and their
% locations for a given set of keypoints.
% 
% [ftDescs,ftLocs] = KPFEAT(img, keypoints) takes a 2D grayscale image
% img(double) and a binary matrix of its corresponding keypoint detections.
% It outputs a 2D matrix, where ftDescs corresponds to feature descriptors
% for the given image detected by downsampling the image, dividing it into
% patches and normalizing bias and gain for each patch. ftLocs corresponds
% to the pixel locations of the keypoints for each identified patch.
% 
% CSC 262 Lab: Feature Descriptors


% Locating the rows and columns where the feature keypoints were detected
[rowk, colk] = find(keypoints);

% Initialize an N(numOfKeypoints)×64 matrix
N = size(rowk, 1);
mopsMatrix = zeros(N, 64);

% Create a Gaussian kernel with a scale of 5 pixels
gauss = gkern(5);

% Apply the Gaussian kernel to the image
blurImg = conv2(gauss, gauss', img, "same");

% Downsample/decimate the image by a factor of 5
downImg = blurImg(1:5:end, 1:5:end);

ftDescs = zeros(N, 64);
for k = 1 : N
    % find the row and column of the selected k keypoint
    kRow = round(rowk(k)/5);
    kCol = round(colk(k)/5);

    % shift to the upper left corner of the 8x8 patch
    kRow = kRow - 3;
    kCol = kCol - 3;

    % find and save the bottom right corner of the patch
    kLowerRow = kRow + 7;
    kLowerCol = kCol + 7;
    
    % check for valid keypoint
    if kRow <= 0 || kCol <= 0 || kLowerRow > size(downImg, 1) || kLowerCol > size(downImg, 2)
        ftDescs(k, :) = NaN;
        continue
    end

    % extract patch
    kPatch = downImg(kRow:kLowerRow, kCol:kLowerCol);

    % Calculating a new 8×8 patch to normalize bias
    meanP = mean(kPatch(:));
    biasKPatch = kPatch - meanP;

    % Calculating a new 8×8 patch to normalize gain
    stdP = std(biasKPatch(:));
    gainKPatch = biasKPatch/stdP;

    ftDescs(k, :) = gainKPatch(:);
end
ftLocs = [rowk, colk];
end