function homographyMatrix = create_homography(sourcePoints, destinationPoints)
% CREATE_HOMOGRAPHY estimates a homography from corresponding 2D points.
%
% homographyMatrix = create_homography(sourcePoints, destinationPoints)
% takes an N-by-2 matrix of source [x,y] coordinates, sourcePoints, and an
% N-by-2 matrix of matching destination coordinates, destinationPoints.
% At least four geometrically suitable point pairs are needed. The function
% solves the resulting linear system and returns homographyMatrix, a 3-by-3
% matrix that maps to homogeneous coordinates, with its lower-right entry fixed at 1.

numberOfPoints = size(sourcePoints,1);
if numberOfPoints < 4 || ~isequal(size(sourcePoints),size(destinationPoints)) || size(sourcePoints,2) ~= 2
    error('Need at least four corresponding 2D points.');
end

% each correspondence provides two linear equations.
coefficientMatrix = zeros(2*numberOfPoints,8);
outputVector = zeros(2*numberOfPoints,1);

for pointIndex = 1:numberOfPoints
    % coordinates of the corresponding input and output points
    sourceX = sourcePoints(pointIndex,1);
    sourceY = sourcePoints(pointIndex,2);
    destinationX = destinationPoints(pointIndex,1);
    destinationY = destinationPoints(pointIndex,2);

    % construct the horizontal and vertical equations.
    coefficientMatrix(2*pointIndex-1,:) = ...
        [sourceX, sourceY, 1, 0, 0, 0, -destinationX*sourceX, -destinationX*sourceY];
    coefficientMatrix(2*pointIndex,:) = ...
        [0, 0, 0, sourceX, sourceY, 1, -destinationY*sourceX, -destinationY*sourceY];
    outputVector(2*pointIndex-1) = destinationX;
    outputVector(2*pointIndex) = destinationY;
end

parameters = coefficientMatrix \ outputVector;

% create the homography with its final entry fixed at 1.
homographyMatrix = [parameters(1), parameters(2), parameters(3);
                    parameters(4), parameters(5), parameters(6);
                    parameters(7), parameters(8), 1];
end
