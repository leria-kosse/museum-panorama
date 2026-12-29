function projectedPoints = cylindrical_points(points, focalLength, width, height)
% CYLINDRICAL_POINTS projects image feature coordinates onto
% a cylindrical surface using the estimated camera focal length.
% This transformation allows us to treat camera rotation as 
% translation in cylindrical coordinates.
%
% projectedPoints = cylindrical_points(points, focal, width, height) takes 
% and Nx2 matrix (points) of feature coordinates, estimated focal length
% (focalLength), and width and height of the original image. It returns 
% projectedPoints, an Nx2 matrix of cylindrical coordinates.
%
% Projection equations: Szeliski (2022), Section 8.2.6.

    % calculate the center of the original image
    centerX = (width + 1)/2;
    centerY = (height + 1)/2;

    x = points(:,1) - centerX;
    y = points(:,2) - centerY;

    % calculate horizontal position using the cylindrical arc length
    cylX = focalLength * atan(x/focalLength);

    % calculate the vertical coordinate using similar triangles
    cylY = focalLength * y ./ sqrt(x.^2 + focalLength^2);

    projectedPoints = [cylX, cylY];

end
