function [panorama, canvas, totalWeights, firstFrameCenter] = cylindrical_stitching(framesFolder, frameNumbers, focalLength, outputScale, ratioThreshold, inlierThreshold, featherWidth)
% CYLINDRICAL_STITCHING constructs a panorama from photographs captured
% through approximately horizontal camera rotation.
%
% [panorama, canvas, totalWeights, firstFrameCenter] =
% cylindrical_stitching(framesFolder, frameNumbers, focalLength, outputScale,
% ratioThreshold, inlierThreshold, featherWidth) matches consecutive frames
% and estimates their translations. It returns the blended panorama, canvas,
% accumulated weights, and first frame center.


% determine the number of selected frames and initialize their positions
numberOfFrames = length(frameNumbers);
framePositions = zeros(numberOfFrames, 2);

% read the first frame and obtain its dimensions
filename = sprintf('frame_%d.png', frameNumbers(1));
imagePath = fullfile(framesFolder, filename);
previousImage = im2double(imread(imagePath));
[height, width, ~] = size(previousImage);


for frameIndex = 2:numberOfFrames
    % read the current frame
    filename = sprintf('frame_%d.png', frameNumbers(frameIndex));
    imagePath = fullfile(framesFolder, filename);
    currentImage = im2double(imread(imagePath));

    % identify corresponding features between consecutive frames
    [matches1, matches2] = match_features(previousImage, currentImage, ratioThreshold);

    % remove repeated coordinates
    [~, uniqueIndexes] = unique(matches2, 'rows', 'stable');
    matches1 = matches1(uniqueIndexes,:);
    matches2 = matches2(uniqueIndexes,:);

    % project matched features and calculate candidate translations
    projectedMatches1 = cylindrical_points(matches1, focalLength, width, height);
    projectedMatches2 = cylindrical_points(matches2, focalLength, width, height);
    displacements = projectedMatches1 - projectedMatches2;

    % estimate a translation using ransac-like approach: one correspondence determines 
    % both translation parameters, so evaluate every candidate instead of randomly sampling matches.
    bestInliers = false(size(displacements,1), 1);
    for candidateIndex = 1:size(displacements,1)
        % measure difference between the candidate and all displacements
        differences = displacements - displacements(candidateIndex,:);
        residuals = sqrt(sum(differences.^2, 2));
        inliers = residuals < inlierThreshold;

        % keep the candidate supported by the most inliers
        if sum(inliers) > sum(bestInliers)
            bestInliers = inliers;
        end
    end

    % estimate translation from the median of the supporting inliers
    displacement = median(displacements(bestInliers,:), 1);

    % accumulate translations relative to the first frame
    framePositions(frameIndex,:) = framePositions(frameIndex-1,:) + displacement;

    % use the current frame for the next comparison
    previousImage = currentImage;
end

%warp and blend photographs
framePositions = round(framePositions * outputScale);
minimumPositions = min(framePositions, [], 1);
framePositions = framePositions - minimumPositions + 1;

for frameIndex = 1:numberOfFrames
    % read the frame 
    filename = sprintf('frame_%d.png', frameNumbers(frameIndex));
    imagePath = fullfile(framesFolder, filename);
    currentImage = im2double(imread(imagePath));
    if outputScale ~= 1
        currentImage = imresize(currentImage, outputScale);
    end
    [sourceHeight, sourceWidth, ~] = size(currentImage);

    % warp the image and reuse the inverse-mapped source coordinates
    [warpedImage, originalX, originalY] = cylindrical_warp(currentImage, focalLength * outputScale);
    [warpedHeight, warpedWidth, channels] = size(warpedImage);

    % identify valid source coordinates and distance to the edges
    validCoordinates = originalX >= 1 & originalX <= sourceWidth & ...
            originalY >= 1 & originalY <= sourceHeight;
    edgeDistance = min(min(originalX-1, sourceWidth-originalX), ...
                       min(originalY-1, sourceHeight-originalY));

    % use feathering to reduce weights near edges and outside the photograph
    weights = single(validCoordinates) .* single(max(0, min(1, (edgeDistance+1)/featherWidth)));

    % allocate a shared canvas once the warped frame dimensions are known
    if frameIndex == 1
        canvasHeight = max(framePositions(:,2)) + warpedHeight - 1;
        canvasWidth = max(framePositions(:,1)) + warpedWidth - 1;
        canvas = zeros(canvasHeight, canvasWidth, channels, 'single');
        totalWeights = zeros(canvasHeight, canvasWidth, 'single');
    end

    rows = framePositions(frameIndex,2) + (0:warpedHeight-1);
    columns = framePositions(frameIndex,1) + (0:warpedWidth-1);

    % accumulate weighted pixel intensities and their total weights
    canvas(rows,columns,:) = canvas(rows,columns,:) + warpedImage .* weights;
    totalWeights(rows,columns) = totalWeights(rows,columns) + weights;
end

% normalize the weighted sum to obtain the blended panorama
panorama = canvas ./ max(totalWeights, eps('single'));
figure; imshow(panorama); title('Cylindrical museum panorama');
imwrite(panorama, 'museum_cylindrical.png');

% return the first frame center
firstFrameCenter = framePositions(1,:) + [(warpedWidth-1)/2, (warpedHeight-1)/2];

end
