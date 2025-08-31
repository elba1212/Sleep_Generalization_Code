function [locations] = locN(N, windowRect, imageDimPix,notHorizontal)

% This function computes the rectangular locations on the screen (in
% pixels) in which N gratings should be drawn. 
% the function assumes that (0,0) are the coordinates of top left corner of
% the screen. first coordinate is vertical, second horizontal.

% Notice that locations are always centered vertically and distributed
% equaly around the horizantal center (so always in a row on screen)

% Inputs:
%     - N - number of gratings to be drawn
%     - windowRect - size of display window. should be a 4-value vector [a,b,c,d] 
%         where (a,b) are coordinates of top left and (c,d) of bottom right 
%         of the rectangular window.
%     - imageDimPix - size of image window (one number, square window)
%     - notHorizontal - optional flag. if true - create spatial locations
%     in square around the horizontal center, instead of purely horizontal
%     locations located on the center line. default - false.
%     
% Output:
%     a matrix of locations. dimension of the matrix - N x 4 (row for every rectangle)

if ~exist('notHorizontal')
    notHorizontal = 0;
end

%  check that dimension of display window and grating window wouldn't
%  exceed the screen with current N, in all orientations:
% len = sqrt(gratingDimPix^2+gratingDimPix^2);    % diagonal
len = imageDimPix;    % square edge

% if (N*len) > windowRect(3)
if ((N+1)*len) >= windowRect(3)
    error ('Grating dimension too big or N too big for this display window');
    
else

    if N == 2 %%Ella: I changed the faces to be closer (2/5 and 3/5 lines instead of 1/3 2/3 lines)
        locations = [2*windowRect(3)/5-imageDimPix/2, windowRect(4)/2-imageDimPix/2, 2*windowRect(3)/5+imageDimPix/2, windowRect(4)/2+imageDimPix/2;...
            3*windowRect(3)/5-imageDimPix/2, windowRect(4)/2-imageDimPix/2, 3*windowRect(3)/5+imageDimPix/2, windowRect(4)/2+imageDimPix/2];

    elseif N == 3
        locations = [windowRect(3)/4-imageDimPix/2, windowRect(4)/2-imageDimPix/2, windowRect(3)/4+imageDimPix/2, windowRect(4)/2+imageDimPix/2;...
            windowRect(3)/2-imageDimPix/2, windowRect(4)/2-imageDimPix/2, windowRect(3)/2+imageDimPix/2, windowRect(4)/2+imageDimPix/2;...
            windowRect(3)*3/4-imageDimPix/2, windowRect(4)/2-imageDimPix/2, windowRect(3)*3/4+imageDimPix/2, windowRect(4)/2+imageDimPix/2];

    elseif N == 4
        if ~notHorizontal
            locations = [windowRect(3)/8-imageDimPix/2, windowRect(4)/2-imageDimPix/2, windowRect(3)/8+imageDimPix/2, windowRect(4)/2+imageDimPix/2;...
                windowRect(3)*3/8-imageDimPix/2, windowRect(4)/2-imageDimPix/2, windowRect(3)*3/8+imageDimPix/2, windowRect(4)/2+imageDimPix/2;...
                windowRect(3)*5/8-imageDimPix/2, windowRect(4)/2-imageDimPix/2, windowRect(3)*5/8+imageDimPix/2, windowRect(4)/2+imageDimPix/2;...
                windowRect(3)*7/8-imageDimPix/2, windowRect(4)/2-imageDimPix/2, windowRect(3)*7/8+imageDimPix/2, windowRect(4)/2+imageDimPix/2];
        else
            locations = [windowRect(3)/4-imageDimPix/2, windowRect(4)/4-imageDimPix/2, windowRect(3)/4+imageDimPix/2, windowRect(4)/4+imageDimPix/2;...
                windowRect(3)/4-imageDimPix/2, windowRect(4)*3/4-imageDimPix/2, windowRect(3)/4+imageDimPix/2, windowRect(4)*3/4+imageDimPix/2;...
                windowRect(3)*3/4-imageDimPix/2, windowRect(4)/4-imageDimPix/2, windowRect(3)*3/4+imageDimPix/2, windowRect(4)/4+imageDimPix/2;...
                windowRect(3)*3/4-imageDimPix/2, windowRect(4)*3/4-imageDimPix/2, windowRect(3)*3/4+imageDimPix/2, windowRect(4)*3/4+imageDimPix/2];
        end
        
    elseif N == 5
        locations = [windowRect(3)/6-imageDimPix/2, windowRect(4)/2-imageDimPix/2, windowRect(3)/6+imageDimPix/2, windowRect(4)/2+imageDimPix/2;...
                windowRect(3)*2/6-imageDimPix/2, windowRect(4)/2-imageDimPix/2, windowRect(3)*2/6+imageDimPix/2, windowRect(4)/2+imageDimPix/2;...
                windowRect(3)*3/6-imageDimPix/2, windowRect(4)/2-imageDimPix/2, windowRect(3)*3/6+imageDimPix/2, windowRect(4)/2+imageDimPix/2;...
                windowRect(3)*4/6-imageDimPix/2, windowRect(4)/2-imageDimPix/2, windowRect(3)*4/6+imageDimPix/2, windowRect(4)/2+imageDimPix/2;...
                windowRect(3)*5/6-imageDimPix/2, windowRect(4)/2-imageDimPix/2, windowRect(3)*5/6+imageDimPix/2, windowRect(4)/2+imageDimPix/2];
        
    elseif N == 8
        locations = [windowRect(3)/9-imageDimPix/2, windowRect(4)/4-imageDimPix/2, windowRect(3)/9+imageDimPix/2, windowRect(4)/4+imageDimPix/2;...
                windowRect(3)/9-imageDimPix/2, windowRect(4)*3/4-imageDimPix/2, windowRect(3)/9+imageDimPix/2, windowRect(4)*3/4+imageDimPix/2;...
                windowRect(3)*3/9-imageDimPix/2, windowRect(4)/4-imageDimPix/2, windowRect(3)*3/9+imageDimPix/2, windowRect(4)/4+imageDimPix/2;...
                windowRect(3)*3/9-imageDimPix/2, windowRect(4)*3/4-imageDimPix/2, windowRect(3)*3/9+imageDimPix/2, windowRect(4)*3/4+imageDimPix/2;...
                windowRect(3)*6/9-imageDimPix/2, windowRect(4)/4-imageDimPix/2, windowRect(3)*6/9+imageDimPix/2, windowRect(4)/4+imageDimPix/2;...
                windowRect(3)*6/9-imageDimPix/2, windowRect(4)*3/4-imageDimPix/2, windowRect(3)*6/9+imageDimPix/2, windowRect(4)*3/4+imageDimPix/2;...
                windowRect(3)*8/9-imageDimPix/2, windowRect(4)/4-imageDimPix/2, windowRect(3)*8/9+imageDimPix/2, windowRect(4)/4+imageDimPix/2;...
                windowRect(3)*8/9-imageDimPix/2, windowRect(4)*3/4-imageDimPix/2, windowRect(3)*8/9+imageDimPix/2, windowRect(4)*3/4+imageDimPix/2];
            
    else error('N must be 2,3,4,5 or 8')
        
    end
    
end
    
    