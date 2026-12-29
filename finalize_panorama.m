function [rectifiedPanorama, closedPanorama] = finalize_panorama(panorama, canvas, totalWeights, firstFrameCenter, verticalScale)
% FINALIZE_PANORAMA produces two representations of the museum: an
% rectified panorama and a loop-closed panorama cylinder.
% 
% The function takes original panorama, weighted RGB canvas, accumulated weights,
% first frame center [x,y], and scaled focal length in pixels.
% Rectification maps a selected quadrilateral to a rectangle. Loop closure 
% operates independently on the original cylindrical panorama to correct 
% accumulated vertical change and blend repeated content.
% The final image and projection parameters are saved, while the function 
% outputs the rectified flat image and final 360-degree cylindrical image.

%% rectification
figure; 
imshow(panorama);
title('Select top-left, top-right, bottom-right, bottom-left corners');
[coordinateX, coordinateY] = ginput(4);
sourcePoints = [coordinateX, coordinateY];

% estimate output dimensions from the lengths of opposite sides
topWidth = norm(sourcePoints(2,:) - sourcePoints(1,:));
bottomWidth = norm(sourcePoints(3,:) - sourcePoints(4,:));
leftHeight = norm(sourcePoints(4,:) - sourcePoints(1,:));
rightHeight = norm(sourcePoints(3,:) - sourcePoints(2,:));
outputWidth = round(mean([topWidth, bottomWidth]));
outputHeight = round(mean([leftHeight, rightHeight]));
destPoints = [1,1; outputWidth,1; outputWidth,outputHeight; 1,outputHeight];

% normalize the coordinates
normalizedSource = sourcePoints / outputWidth;
normalizedDestination = destPoints / outputWidth;

% calculate a homography 
normalizedHomography = create_homography(normalizedSource, normalizedDestination);
normalizationMatrix = [1/outputWidth,0,0; 0,1/outputWidth,0; 0,0,1];

% rectify the panorama using homography warping 
homographyMatrix = normalizationMatrix \ (normalizedHomography * normalizationMatrix);
rectifiedPanorama = warp_homography(double(panorama), homographyMatrix, [0.5,outputWidth+0.5], [0.5,outputHeight+0.5]);

figure; 
imshow(rectifiedPanorama); 
title('Rectified panorama');
imwrite(rectifiedPanorama,'museum_rectified_2.png');

%% loop closure 

[panoramaHeight, panoramaWidth, channels] = size(panorama);
figure; 
imshow(panorama); 
hold on;
leftPoints = zeros(3,2);
rightPoints = zeros(3,2);

% get 3 correspondences to estimate the translation
for pairIndex = 1:3
    title(sprintf('Pair %d: select feature near left end',pairIndex));
    [coordinateX,coordinateY] = ginput(1);
    leftPoints(pairIndex,:) = [coordinateX,coordinateY];
    plot(coordinateX,coordinateY,'go');
    title(sprintf('Pair %d: select same feature near right end',pairIndex));
    [coordinateX,coordinateY] = ginput(1);
    rightPoints(pairIndex,:) = [coordinateX,coordinateY];
    plot(coordinateX,coordinateY,'ro');
end
loopDisplacements = rightPoints - leftPoints;
period = round(median(loopDisplacements(:,1)));
verticalChange = median(loopDisplacements(:,2));
verticalSlope = verticalChange / period;
overlapWidth = panoramaWidth - period;

% correct vertical change and calculate the full
% corrected height, then inverse-map each output coordinate to the source.
minimumY = floor(min(1,1-verticalSlope*(panoramaWidth-1)));
maximumY = ceil(max(panoramaHeight,panoramaHeight-verticalSlope*(panoramaWidth-1)));
[outputX,outputY] = meshgrid(1:period,minimumY:maximumY);
closedSum = zeros(size(outputX,1),period,channels,'single');
closedWeights = zeros(size(outputX),'single');

% this whole loop helps to fold the repeated portion onto the first revolution: 
% it combines the two copies and interpolates rgb and weights.
for offset = [0,period]
    sourceX = outputX + offset;
    sourceY = outputY + verticalSlope*(sourceX-1);
    fadeFraction = min(1,max(0,(outputX-1)/max(overlapWidth-1,1)));
    if offset == 0
        fade = fadeFraction;
    else
        fade = 1-fadeFraction;
    end
    % use single pixels wherever there is only one pixel out of two
    otherX = outputX + period - offset;
    otherY = outputY + verticalSlope*(otherX-1);
    otherWeight = interp2(totalWeights,otherX,otherY,'linear',0);
    fade(otherWeight<=0) = 1;
    sampledWeights = interp2(totalWeights,sourceX,sourceY,'linear',0);
    closedWeights = closedWeights + single(sampledWeights.*fade);
    for channel = 1:channels
        sampledValues = interp2(canvas(:,:,channel),sourceX,sourceY,'linear',0);
        closedSum(:,:,channel) = closedSum(:,:,channel) + single(sampledValues.*fade);
    end
end
closedPanorama = closedSum ./ max(closedWeights,eps('single'));
closedCenterRow = firstFrameCenter(2)-verticalSlope*(firstFrameCenter(1)-1)-minimumY+1;
closedVerticalScale = verticalScale;


figure; 
imshow(closedPanorama); 
title('Closed 360-degree cylindrical panorama');

imwrite(closedPanorama,'museum_closed_2.png');
save('museum_closed.mat','closedPanorama','closedCenterRow','closedVerticalScale');
end
