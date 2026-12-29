function projective_stitching()
% projective_stitching creates a panorama using homography-based stitching.
%
% projective_stitching() reads selected frames from extracted_frames,
% matches neighboring images, estimates homographies, and warps and blends
% them into a panorama. It displays the panorama and saves it as
% museum_panorama.png.

clear; close all; rng(1);
% choose frames and matching settings
frameNumbers = 51:10:251;
numFrames = numel(frameNumbers);
ratioThreshold = 0.5;
frames = cell(1,numFrames);
transforms = zeros(3,3,numFrames);
% the first frame starts with the identity transformation
transforms(:,:,1) = eye(3);
%% load frames
for i = 1:numFrames
    filename = sprintf('frame_%d.png',frameNumbers(i));
    frames{i} = im2double(imread(fullfile('extracted_frames',filename)));
end
%% match features and estimate homographies
for i = 2:numFrames
    [matched1,matched2] = match_features(frames{i-1},frames{i},ratioThreshold);
    % remove repeated matches to the same point in the second frame
    [~,uniqueIdx] = unique(matched2,'rows','stable');
    matched1 = matched1(uniqueIdx,:); matched2 = matched2(uniqueIdx,:);
    % map the current frame to the previous frame using RANSAC
    [H,inliers] = ransac_homography(matched2,matched1);
    % combine transformations to map the current frame to the first frame
    transforms(:,:,i) = transforms(:,:,i-1)*H;
    % rescale the matrix
    transforms(:,:,i) = transforms(:,:,i)/norm(transforms(:,:,i),'fro');
end
% use middle frame as the reference 
reference = ceil(numFrames/2);
referenceH = transforms(:,:,reference);
for i = 1:numFrames
    transforms(:,:,i) = referenceH \ transforms(:,:,i);
end
% find the panorama boundaries
[height,width,channels] = size(frames{1});
corners = [1,width,width,1;1,1,height,height;1,1,1,1];
allCorners = [];
for i = 1:numFrames
    % map the four corners into the shared coordinate system
    warpedCorners = transforms(:,:,i)*corners;
    % check for unstable mappings before dividing
    denominator = warpedCorners(3,:);
    if any(abs(denominator)<1e-10) || (min(denominator)<0 && max(denominator)>0)
        error('Unstable homography for frame %d.',frameNumbers(i));
    end
    warpedCorners = warpedCorners(1:2,:)./denominator;
    allCorners = [allCorners,warpedCorners];
end
% find the output boundaries that contain all mapped corners
xRange = [floor(min(allCorners(1,:)))-0.5,ceil(max(allCorners(1,:)))+0.5];
yRange = [floor(min(allCorners(2,:)))-0.5,ceil(max(allCorners(2,:)))+0.5];
canvasWidth = round(diff(xRange)); canvasHeight = round(diff(yRange));
%% warp and blend
canvas = zeros(canvasHeight,canvasWidth,channels);
totalWeights = zeros(canvasHeight,canvasWidth);
for i = 1:numFrames
    % warp the frame and add its weighted pixel values to the canvas
    [warpedFrame,weights] = warp_homography(frames{i},transforms(:,:,i),xRange,yRange);
    canvas = canvas + warpedFrame.*weights;
    totalWeights = totalWeights + weights;
end
% divide by the total weight at each pixel
panorama = canvas./max(totalWeights,eps);

% display and save the result
figure; 
imshow(panorama); 
title('Homography-Based Museum Panorama');

imwrite(panorama,'museum_panorama.png');

end
