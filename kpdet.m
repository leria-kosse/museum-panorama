function detections = kpdet(img)
% KPDET Detects interest points in an image using the Szeliski corner detector 
% 
% detections = KPDET(img) takes a 2D grayscale image img(double) and 
% outputs a 2D matrix detections of the same dimensions, where true values 
% represent detected keypoints. The function first computes spatial 
% derivatives using Gaussian derivative kernels at scale 1.0 and then smooths 
% the squared and cross-derivative terms with a Gaussian filter. 
% Using these smoothed components, it calculates the feature strength as det(A)/tr(A). 
% Lastly, it identifies keypoint locations by thresholding out flat background 
% regions and finding local maxima. 
% 
% CSC 262 Lab: Feature Detection (giving credits to Nam Do)



% Gaussian and first derivative Gaussian (scale 1)
gauss = gkern(1);
dGauss = gkern(1, 1);

% Gaussian kernel to average of scale 1.5
gaussAvg = gkern(1.5);

% Image derivatives 
% x derivative - derivative along horizontal direction
Ix = conv2(gauss, dGauss, img, 'same');

% y derivative - derivative along vertical direction
Iy = conv2(dGauss, gauss, img, 'same');

% Products of derivatives
Ix2 = Ix.^2;
Iy2 = Iy.^2;
IxIy = Ix .* Iy;

% Blur each entry of the feature matrix A
A11 = conv2(gaussAvg, gaussAvg, Ix2, 'same');
A22 = conv2(gaussAvg, gaussAvg, Iy2, 'same');
A12 = conv2(gaussAvg, gaussAvg, IxIy, 'same');

% Determinant of A
detA = A11 .* A22 - A12 .^2;

% Trace of A
traceA = A11 + A22;

% Final measure of feature strength
featureStrength = detA ./ traceA;


% Set a threshold
threshold = 0.001;
aboveThreshold = featureStrength > threshold;
localMax = maxima(featureStrength);

detections = localMax & aboveThreshold;

end