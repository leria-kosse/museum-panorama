function extract_video_frames()
% extract_video_frames saves every nth frame from pictures/museum_vid.mp4
% as a png in the extracted_frames folder. filenames keep the original
% video frame numbers.

museum_video = VideoReader("pictures/museum_vid.mp4");
% choose the interval between saved frames
n = 10;
% create the output folder if needed
if ~isfolder('extracted_frames')
    mkdir('extracted_frames');
end

% read and save each selected frame
for frameIdx = 1:n:museum_video.NumFrames
    frame = read(museum_video, frameIdx);
    filename = sprintf('frame_%d.png', frameIdx);
    imwrite(frame, fullfile('extracted_frames', filename));
end
end
