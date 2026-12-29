function [bestH, bestInliers] = ransac_homography(src, dst)
% RANSAC_HOMOGRAPHY estimates a homography from matched point pairs.
%
% [bestH, bestInliers] = ransac_homography(src, dst) takes matching N-by-2
% arrays of source and destination [x,y] coordinates. It returns bestH, a
% 3-by-3 matrix mapping src to dst, and bestInliers, an N-by-1 logical
% vector marking the matches that fit the estimated homography. At least
% four corresponding point pairs are required.

% check that there are enough matching points
N = size(src,1);
if N < 4 || ~isequal(size(src),size(dst))
    error('At least four corresponding points are required.');
end

% set the number of trials and the inlier threshold in pixels
numIterations = 1000;
threshold = 4;
bestCount = 0;
bestError = inf;
bestH = [];
bestInliers = false(N,1);

% normalize the points to improve numerical stability
center = mean([src; dst],1);
scale = max(abs([src; dst]-center),[],'all');
if scale <= eps, error('Invalid point configuration.'); end
srcNorm = (src-center)/scale;
dstNorm = (dst-center)/scale;
T = [1/scale,0,-center(1)/scale; 0,1/scale,-center(2)/scale; 0,0,1];

% convert source points to homogeneous coordinates
srcHomogeneous = [src,ones(N,1)]';
for i = 1:numIterations
    % estimate a candidate from four random matches
    sample = randperm(N,4);
    try
        Hn = create_homography(srcNorm(sample,:),dstNorm(sample,:));
        if rcond(Hn) < 1e-8, continue; end
        % convert the homography back to pixel coordinates
        H = T \ (Hn*T);
    catch
        continue;
    end

    % project the source points and measure their errors
    predicted = H*srcHomogeneous;
    predicted = (predicted(1:2,:)./predicted(3,:))';
    errors = sqrt(sum((predicted-dst).^2,2));

    % mark matches within the threshold as inliers
    inliers = errors < threshold;
    count = sum(inliers);
    totalError = sum(errors(inliers));

    % prefer the model with more inliers, then lower total error
    if count >= 4 && (count > bestCount || (count == bestCount && totalError < bestError))
        bestCount = count;
        bestError = totalError;
        bestH = H;
        bestInliers = inliers;
    end
end
if bestCount < 4, error('RANSAC could not find a reliable homography.'); end

% refine the best homography using all inliers
try
    Hn = create_homography(srcNorm(bestInliers,:),dstNorm(bestInliers,:));
    H = T \ (Hn*T);
    predicted = H*srcHomogeneous;
    predicted = (predicted(1:2,:)./predicted(3,:))';
    errors = sqrt(sum((predicted-dst).^2,2));
    inliers = errors < threshold;

    % keep the refined model if it retains at least as many inliers
    if rcond(Hn) >= 1e-8 && sum(inliers) >= bestCount
        bestH = H;
        bestInliers = inliers;
    end
catch
    % keep the original model if refinement fails
end
end
