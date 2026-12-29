function [warpedImage, weights] = warp_homography(img, homographyMatrix, xRange, yRange)
% WARP_HOMOGRAPHY transforms a grayscale or RGB image by inverse mapping.
%
% [warpedImage, weights] = warp_homography(img, homographyMatrix, xRange, yRange)
% takes a floating-point source image, img, a 3-by-3 source-to-destination
% homography, homographyMatrix, and the horizontal and vertical output
% boundaries, xRange and yRange. It returns warpedImage, sampled on the
% output grid by interpolation, and weights ranging from 0 to 1.
% Pixels outside the source image remain zero.


outputWidth = round(diff(xRange));
outputHeight = round(diff(yRange));
[height,width,channels] = size(img);
warpedImage = zeros(outputHeight,outputWidth,channels);
weights = zeros(outputHeight,outputWidth);
featherWidth = 60;

% sample at pixel centers within the specified output boundaries
outputX = xRange(1) + ((1:outputWidth)-0.5)*diff(xRange)/outputWidth;
for row = 1:outputHeight
    outputY = yRange(1)+(row-0.5)*diff(yRange)/outputHeight;
    outputPoints = [outputX; repmat(outputY,1,outputWidth); ones(1,outputWidth)];

    % apply the inverse homography and convert homogeneous coordinates
    sourcePoints = homographyMatrix \ outputPoints;
    sourceX = sourcePoints(1,:)./sourcePoints(3,:);
    sourceY = sourcePoints(2,:)./sourcePoints(3,:);

    % ignore coordinates outside the source photograph
    validCoordinates = sourceX >= 1 & sourceX <= width & sourceY >= 1 & sourceY <= height;
    if ~any(validCoordinates), continue; end
    validX = sourceX(validCoordinates);
    validY = sourceY(validCoordinates);

    % identify the four neighboring pixels
    leftColumn = floor(validX);
    topRow = floor(validY);
    rightColumn = min(leftColumn+1,width);
    bottomRow = min(topRow+1,height);
    horizontalFraction = validX-leftColumn;
    verticalFraction = validY-topRow;

    % convert neighboring row-column coordinates to linear indices
    topLeft = sub2ind([height,width],topRow,leftColumn);
    topRight = sub2ind([height,width],topRow,rightColumn);
    bottomLeft = sub2ind([height,width],bottomRow,leftColumn);
    bottomRight = sub2ind([height,width],bottomRow,rightColumn);

    % estimate each color channel using interpolation.
    for channelIndex = 1:channels
        channel = img(:,:,channelIndex);
        values = (1-horizontalFraction).*(1-verticalFraction).*channel(topLeft) + ...
                 horizontalFraction.*(1-verticalFraction).*channel(topRight) + ...
                 (1-horizontalFraction).*verticalFraction.*channel(bottomLeft) + ...
                 horizontalFraction.*verticalFraction.*channel(bottomRight);
        warpedImage(row,validCoordinates,channelIndex) = values;
    end
    % feathering weights used by projective stitching.
    if nargout > 1
        distanceToEdge = min([validX-1; width-validX; validY-1; height-validY],[],1);
        weights(row,validCoordinates) = min((distanceToEdge+1)/featherWidth,1);
    end
end
end
