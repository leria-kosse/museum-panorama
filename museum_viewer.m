function museum_viewer()
% MUSEUM_VIEWER displays the reconstructed museum interactively.
%
% museum_viewer() maps the previously finalized panorama onto a cylindrical
% surface. A virtual camera is placed at the center of the cylinder,
% and MATLAB graphics provide perspective rendering to explore the museum 
%
% Adapted from Eric Ludlam (2023), Axes Camera Properties for viewing
% Panorama Images in MATLAB, MathWorks MATLAB blog.
% https://blogs.mathworks.com/matlab/2023/08/16/axes-camera-properties-for-viewing-panorama-images-in-matlab/

% load the panorama, its saved projection parameters, and get its
% dimensions
museumData = load('museum_closed.mat');
panorama = museumData.closedPanorama;
[height,width,~] = size(panorama);

% duplicate the first column at the cylinder seam and flip the rows because 
% the cylindrical surface increases upward and image downward (different
% (0,0) points).
texture = flipud(cat(2,panorama,panorama(:,1,:)));

% I use a unit cylinder because the physical room dimensions are unknown.
radius = 1;
numberOfSegments = width;
[xCoords,yCoords,zCoords] = cylinder(radius,numberOfSegments);

% convert the top and bottom image rows into cylindrical heights.
topHeight = (museumData.closedCenterRow-1)/museumData.closedVerticalScale;
bottomHeight = (museumData.closedCenterRow-height)/museumData.closedVerticalScale;

% rescale the default unit cylinder height to match the panorama
zCoords = bottomHeight + zCoords*(topHeight-bottomHeight);

% create the viewer and map the panorama onto the cylindrical surface.
figure('Name','Virtual Museum Reconstruction','NumberTitle','off');
surf(xCoords,yCoords,zCoords,texture,'FaceColor','texturemap','EdgeColor','none');

% set the camera at origin, looking horizontally along the positive X-axis, 
% with positive positive Z-axis as the upward direction with 60 degree range 
daspect([1,1,1]); axis tight; axis off; axis vis3d;
camproj('perspective'); campos([0,0,0]); camtarget([1,0,0]);
camup([0,0,1]); camva(60);

cameratoolbar('show');
cameratoolbar('setmode','pan');
end
