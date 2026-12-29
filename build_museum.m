function closedPanorama = build_museum()
% BUILD_MUSEUM defines reconstruction parameters and runs the pipeline.
% Run museum_viewer separately to explore the saved reconstruction.

% variable definitions
framesFolder = 'extracted_frames';
frameNumbers = 1:10:1091;
focalLength = 1200;
outputScale = 0.5;
ratioThreshold = 0.5;
inlierThreshold = 5;
featherWidth = 60;

% cylindrical stitching
[panorama, canvas, totalWeights, firstFrameCenter] = ...
    cylindrical_stitching(framesFolder, frameNumbers, focalLength, ...
    outputScale, ratioThreshold, inlierThreshold, featherWidth);
verticalScale = focalLength * outputScale;

% finalizing the panorama
[~, closedPanorama] = finalize_panorama(panorama, canvas, ...
    totalWeights, firstFrameCenter, verticalScale);

museum_viewer();
end
