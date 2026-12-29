function [matches1, matches2] = match_features(frame1, frame2, ratioThreshold)
% MATCH_FEATURES identifies corresponding feature points between
% two images using squared Euclidean distance.
%
% [matches1, matches2] = match_features(frame1, frame2, ratioThreshold)
% converts frame1 and frame2 images to grayscale, detects keypoints, and 
% calculates their descriptors using kpdet and kpfeat from previous CSC262 
% labs. Invalid descriptors and their corresponding feature locations are removed.
% Then, each descriptor from the first image is compared with descriptors 
% from the second image using squared Euclidean distances. Lastly, there is 
% a ratio test (threshold = ratioThreshold) between the smallest and second 
% smallest distances to reject ambiguous matches. The matches are returned 
% in [x, y] order in matches1 and matches2.

% convert to grayscale
frame1_gray = rgb2gray(frame1);
frame2_gray = rgb2gray(frame2);

% detect feature keypoints
keypoints1 = kpdet(frame1_gray);
keypoints2 = kpdet(frame2_gray);

% calculate feature descriptors and their locations
[descs1, locs1] = kpfeat(frame1_gray, keypoints1);
[descs2, locs2] = kpfeat(frame2_gray, keypoints2);

% identify descriptors containing only finite values and remove the ones
% invalid (NaN or Inf)
valid1 = all(isfinite(descs1), 2);
valid2 = all(isfinite(descs2), 2);

descs1 = descs1(valid1, :);
locs1 = locs1(valid1, :);

descs2 = descs2(valid2, :);
locs2 = locs2(valid2, :);

% initialize empty matrices
matches1 = zeros(0, 2);
matches2 = zeros(0, 2);

% at least two matches are required for the ratio test
if size(descs2, 1) < 2
    return;
end

% Identify matches, calculate squared Euclidean distances, do ratio test,
% get best match
for k = 1:size(descs1, 1)
    difference = descs2 - descs1(k, :);
    distances = sum(difference.^2, 2);
    [sortedDistances, indexes] = sort(distances);
    if sortedDistances(2) == 0 || sortedDistances(1)/sortedDistances(2) >= ratioThreshold
        continue;
    end

    % save feature coordinates in matches 1 and 2
    matches1(end+1, :) = locs1(k, [2, 1]);
    matches2(end+1, :) = locs2(indexes(1), [2, 1]);

end
end