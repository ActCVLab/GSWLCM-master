addpath('./RWtools');
addpath('./RWtools/util');

 % Input data
img = imread('1.bmp'); 
mysize=size(img);
if numel(mysize)>2
    img=rgb2gray(img); 
end

% Execution algorithm
SimThk= 0.8;  % SimThk: Global similarity weights
wSize= 19;  % wSize£ºImage patch size 
RW_beta = 15; % RW_beta: RW parameter
out  = GSWLCM( img,RW_beta,SimThk,wSize );

% Visualization
figure;
subplot(121);
imshow(img);
subplot(122);
imshow(out);