%% PANORAMIC 3D MUSEUM RECONSTRUCTION
% Valeriia Kosse | CSC 262: Computer Vision
%
% Run the examples below from the project folder in MATLAB.
% Keep the functions, extracted_frames folder, and museum_closed.mat together.

%% 1. View the saved museum (no reconstruction needed)
% museum_viewer();
%
% This loads museum_closed.mat and opens the interactive viewer.
% Drag to look around the room and use the camera toolbar to zoom.

%% 2. Cylindrical stitching - rebuild the full museum
% build_museum();
%
% This uses all 110 selected frames (1:10:1091). The reconstruction
% settings can be changed at the beginning of build_museum.m.
% When the panorama appears, select four corners of the valid image
% region in this order: top left, top right, bottom right, bottom left.
% This creates a separate rectified image.
%
% For loop closure, select three pairs of matching physical features:
% Click a feature near the left end, then the same feature near the
% right end. Repeat for two more distinct features.
%
% The closed panorama is saved to museum_closed.mat, replacing the
% previous saved reconstruction, and the viewer opens automatically.
% To view the result again without rebuilding, run museum_viewer().

%% 3. Projective stitching: Earlier reconstruction approach
% projective_stitching;
%
% This is a separate experiment using homographies and RANSAC instead
% of cylindrical projection. It uses frames 51:10:251 by default.
% Change frameNumbers at the top of projective_stitching.m to test a
% smaller set of overlapping images. 
% The panorama is displayed and saved as museum_panorama.png.
% This output is not used by museum_viewer.

%% 4. Optional: Extract frames from the original video
% The selected frames are already included, so this step is not needed
% to run either stitching example. To extract them again, place the
% original video at pictures/museum_vid.mp4 and run:
%
% extract_video_frames;
%
% This saves every nth frame starting at frame 1 in extracted_frames.
% Existing files with the same names will be overwritten.
