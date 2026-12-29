# Panoramic 3D Museum Reconstruction

Valeriia Kosse | CSC 262: Computer Vision, Grinnell College

A MATLAB pipeline that turns video of a gallery at Grinnell College into an interactive 360-degree panorama. It matches features between 110 overlapping frames, aligns them using cylindrical projection, closes the loop, and maps the result onto a cylinder that can be explored from the camera's position.

![Final closed 360-degree panorama of the gallery](museum_closed.png)

## How it works

1. **Homography and warping:** estimate a planar homography from point pairs and apply it by inverse mapping with bilinear interpolation.
2. **Feature matching:** detect corners, describe them with MOPS-style 8x8 patches, and match them with a nearest-neighbor ratio test.
3. **RANSAC:** estimate a homography that is robust to incorrect matches.
4. **Projective stitching:** chain homographies between frames and blend with distance-weighted feathering. Distortion grows as more frames are added.
5. **Cylindrical stitching:** project frames onto a cylinder, so camera rotation becomes a translation, estimated by a deterministic consensus method.
6. **Finalization and viewer:** correct vertical drift, join the overlapping ends, and display the panorama on a 3D cylinder.

The viewer gives the impression of a 3D room, but the pipeline does not recover depth or physical geometry.

## Requirements

- MATLAB with the Image Processing Toolbox
- `gkern.m` and `maxima.m`, CSC 262 lab helper functions that are **not included** here. Both stitching pipelines need them on the MATLAB path; the viewer does not.

## Usage

Run these from the project folder in MATLAB.

| Command | What it does |
| --- | --- |
| `museum_viewer()` | Opens the saved museum. Drag to look around. |
| `build_museum()` | Rebuilds the panorama from all 110 frames, with some manual point selection. |
| `projective_stitching` | Runs the earlier homography-based approach on frames 51 to 251. |
| `extract_video_frames` | Re-extracts frames from `pictures/museum_vid.mp4` (video not included). |

During `build_museum()`, you will be asked to:

1. Select the corners of the valid image region: top left, top right, bottom right, bottom left.
2. Select three pairs of matching features, each time clicking near the left end and then the same feature near the right end.

## Known issue

`build_museum()` overwrites `museum_closed.mat` and stores the panorama as `finalPanorama`, while `museum_viewer` reads `closedPanorama`. Keep a copy of the original file before rebuilding.

## Files

| File | Purpose |
| --- | --- |
| `build_museum.m` | Main entry point and reconstruction settings |
| `create_homography.m`, `warp_homography.m` | Homography estimation and inverse warping |
| `kpdet.m`, `kpfeat.m`, `match_features.m` | Feature detection, description, and matching |
| `ransac_homography.m` | Robust homography estimation |
| `projective_stitching.m` | Homography-based panorama |
| `cylindrical_points.m`, `cylindrical_warp.m`, `cylindrical_stitching.m` | Cylindrical panorama |
| `finalize_panorama.m` | Rectification, drift correction, and loop closure |
| `museum_viewer.m` | Interactive viewer |
| `extracted_frames/` | The 110 input frames |

## References and credits

- Brown, Szeliski, and Winder (2005), *Multi-image matching using multi-scale oriented patches*
- Fischler and Bolles (1981), *Random sample consensus*
- Hartley and Zisserman (2004), *Multiple View Geometry in Computer Vision*
- Szeliski (2006), *Image alignment and stitching: A tutorial*
- Szeliski (2022), *Computer Vision: Algorithms and Applications*
- The viewer is adapted from [Eric Ludlam's MATLAB panorama post](https://blogs.mathworks.com/matlab/2023/08/16/axes-camera-properties-for-viewing-panorama-images-in-matlab/) (2023).
- `kpdet.m` and `kpfeat.m` come from CSC 262 labs; `kpdet.m` credits Nam Do.
