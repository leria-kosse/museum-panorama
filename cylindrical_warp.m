function [warpedImage, originalX, originalY] = cylindrical_warp(img, focalLength)
% CYLINDRICAL_WARP projects an image onto cylindrical surface.
%
% [warpedImage, originalX, originalY] = cylindrical_warp(img, focalLength)
% takes original image, img, to be projected and estimated camera focal length, 
% focalLength. It then calculates the dimensions of the projected image and 
% generates a grid containing its output pixel coordinates. Lastly, I use 
% inverse cylindrical projection to get the corresponding coordinates in 
% the original image to those translated and use interpolation to estimate 
% pixel intensities from neighboring pixels. The outputs are cylindrically 
% projected image(warpedImage), and originalX and Y which are corresponding 
% horizontal and vertical original image coordinates.

    % get image dimensions and center
    [height, width, channels] = size(img);
    centerX = (width+1)/2;
    centerY = (height+1)/2;

    % calculate the width of the projection
    originalHalfWidth = (width-1)/2;
    projectedHalfWidth = floor(focalLength * atan(originalHalfWidth/focalLength));

    % get cylindrical projection coordinates
    [cylindricalX, cylindricalY] = meshgrid(-projectedHalfWidth:projectedHalfWidth, (1:height)-centerY);

    % find corresponding coordinates in the original image
    originalX = focalLength*tan(cylindricalX/focalLength) + centerX;
    originalY = cylindricalY./cos(cylindricalX/focalLength) + centerY;

    warpedImage = zeros(height, 2*projectedHalfWidth+1, channels, 'single');

    % get pixel intensities for projected pixels using interpolation
    for channel = 1:channels
        warpedImage(:,:,channel) = single(interp2(double(img(:,:,channel)), originalX, originalY, 'linear', 0));
    end
end
