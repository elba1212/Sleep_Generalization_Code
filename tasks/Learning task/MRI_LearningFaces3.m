function [log, accumWinnings] = MRI_LearningFaces3(MWfaces,originals, pairs, instructions, numOfTrials, accumWinnings,N, ProbabilityOfReward, RewardMagnitude,feedback,randomValue,flipText,training, eyetracking, scanning, sub_num,initial_pnts,session)

% This function executes a simple instrumental learning of faces,
% using reward and punishment. On evert trial, subject see morphed
% faces on the screen and has to learn the morphs which results
%  in reward and those which results in punishment:
% the face taken from Y faces on morph axis between 2 faces, 0 and Y are the
% original faces on the edges.
% some trials are helpless trials that the paricipant cannot choose (or both stimuli are smae??)
%
%
% Inputs:
%     - MWfaces - Men/Women faces
%     - Originals - the source faces we use as the original faces (between them we
%       create the morph images)
%     - Pairs - a vector size N X <numOfTtials> holding the pairs (or more) of stimuli that will be shown on the screen together.
%     - Instructions - the jpg file of the instructions
%     - numOfTrials - number of trials
%     - accumWinnings - accumulated reward so far
%     - N - number of stimuli on the screen (number of arms)
%     - ProbabilityOfReward - probability for the required learning
%       ProbabilityOfReward should be between 0 and 1, defaults to 1.
%     - RewardMagnitude - points gain or lose in each trial
%       every choice. defaults to 1.
%     - Feedback - determine if the feedback is on (1) or off (0)
%     - RandomValue - assign the value (positive/negative/neutral) to the faces randomly
%     - flipText - for some computers the hebrew text is fliped to flip it back set this value to 1
%     - eyetracking - if we use eyetracking in this run
%     - training - present/ skip training

% Output:
%     - log - a struct holding various fields corresponding to behaviour
%       of the subject on every trial:
%         * subjects' choice
%         * RT - a vector size NumOfTrials*1 holds the response time for each trial
%         * RandomValue - assign the value (positive/negative/neutral) to the faces randomly
%         * Pairs - a matrix size numOfTtials*N holding the pairs (or
%             more) of stimuli that was shown on the screen together.
%         * PairsValue - a matrics size N*numOfTtials holding the value of reward for pairs (or
%             more) of stimuli that was shown on the screen together.
%         * Reward - a vector size numOfTtials*1, that holds the reward
%         that the participant recive in each trial.
%         * Response - a vector size numOfTtials*1, that holds the actual
%           key press by the participant - left(1) or right(2)
%          *subjectChoice - a vector size numOfTtials*1, that holds the subjects choice of face (1 or 2) with respect to the original stimuli order (face 1 or face 2), and not the choice according to location on the screen!
%          *correctResponse -  the correct respose that the participant should choose to maximize his point ( with respect to the original faces order, and not the choice according to location on the screen!) 1-left. 2 right, NaN - no correct response
%         * correct - a vector size numOfTtials*1, that holds for each
%         trial if the response was correct(1) or incorrect choice (0) or
%         that there is no correct response (NaN)
%         * spatialLocations - a matrix size numOfTtials*N holding the order of the stimuli on the screen for each trial
%         * helpless - a vector size numOfTtials*1, that holdsfor each
%            trial the choice that the subject has (if he could choose rewarding option or not):nan - not a helpless trial, -1-punshment vs. punishment, 0-neutral vs. neutral, 1-rewars vs. reward
%         * ExpTime - the time of this session in secs
%         * faces - the source faces that were use
%         * cumulativeReward - number of points earned in this session
%         * shuffledTrialsOrder - The specific order of trials for this participant
%         * originalOrder - The indices to put in the prameters to organize back in the original order ( [~, originalOrder] = sort(shuffledTrialsOrder) )
%         * WrongKeyTrial - vectors that holds all the number of trails   that the subject press wrong key
%         * WrongKeyPair - holds the specific stimuli that were presented
%           when the subject pressed the wrong key
%         * TooSlowTrial - vectors that holds all the number of trails
%           that the response were too slow
%          * TooslowPair - holds the specific stimuli that were presented
%          when the subject responded too slow
%           * positiveFace - whish original face associated to reward
%           * neutralFace - whish original face associated to 0
%           * neutralFace - whish original face associated to punishment
%
%     -accumWinnings - holds the accumulated reward including this session

HideCursor()

%define paths again within function
pathsLearningFaces

%define frame times
viewTime = 3;
rewardTime = 2;
fixCrossTime1 = px_uniform(1, 4, numOfTrials+1);
fixCrossTime2 = px_uniform(1, 4, numOfTrials+1);

%loading global pathes
global facesPathMen facesPathWomen textPath trainingPath t_scanner

%Init variables for saving
t_scanner = NaN;
t_scanner2 = NaN;
TimePoint1MRI = NaN;
TimePoint2MRI = NaN;
TimePoint1ET = NaN;
TimePoint2ET = NaN;
status_AG_startTime1 = NaN;
status_AG_startTime2 = NaN;
startTime = NaN;
endTime = NaN;



% check input
if nargin < 4
    error( 'not enough input arguments')
end

if ~exist('N','var')
    N=2;
end

if ~exist('ProbabilityOfReward','var')
    ProbabilityOfReward = 1;
elseif ProbabilityOfReward > 1 || ProbabilityOfReward < 0
    error ('Probability of reward must be between 0 and 1')
end

if ~exist('RewardMagnitude','var')
    RewardMagnitude = 10;
end

% if ~exist('accumWinnings','var')
%     accumWinnings = 0;
% end

if ~exist('feedback','var')
    feedback = 1;
end

%IS THIS WHERE WE INSERT JITTER? ##
if ~exist('randomValue','var')
    randomValue = randsample([-1,0,1],length(Originals));
end


% men or woman stimuli
if MWfaces=='m'
    facesPath=facesPathMen;
elseif MWfaces=='w'
    facesPath=facesPathWomen;
else
    error ('Choose men or woman faces stimuli (m/w)')
end

%% Initial screen settings:
% Get the screen numbers
screens = Screen('Screens');

% Draw to the external screen if avaliable
screenNumber = max(screens);

% open a black screen
black = BlackIndex(screenNumber);
[windowPtr, windowRect] = Screen('OpenWindow', screenNumber, black);% windowPtr - open display, window windowRect - size of display window

% read in fix cross
fixCrossWhite = imread([textPath,'fixCrossWhite.jpg']);
fixCrossYellow = imread([textPath,'fixCrossYellow.jpg']);
fixIndW= Screen('MakeTexture', windowPtr, fixCrossWhite);
fixIndY= Screen('MakeTexture', windowPtr, fixCrossYellow);


% faceDim - size (rectangle) of stimulus
tmp_image=imread([facesPath,'originals\1.jpg']);
faceDim = size(tmp_image,1); % only square stimuli

% compute spatial locations for stimuli
locationN = locN(N,windowRect,faceDim);

% Initialize the keyboard queue to collect resopnse
PsychHID('KbQueueCreate') %Creates a queue for events generated by an input device (keyboard, keypad, mouse, ...).
PsychHID('KbQueueStart') %Starts the queue for input events generated by a device.
PsychHID('KbQueueFlush',[], 3); %Flushes all scored and unscored keyboard events from a queue.

% Set keys ( scanning: 1 and 2 in the button box, no scanning: right and left arrows )
if scanning
    rightKey = KbName('2@'); % this should be the code of the right arrow
    leftKey = KbName('1!'); % this should be the code of the left arrow
else
    rightKey = KbName('RightArrow'); % this should be the code of the right arrow
    leftKey = KbName('LeftArrow'); % this should be the code of the left arrow
end

escapeKey = KbName('Escape'); % KbName('ESCAPE'); % TS

%% INSTRUCTIONS
i=1;
while i<8
    inst = imread([textPath, instructions{i}]);
    Screen('PutImage', windowPtr, inst);
    Screen('Flip',windowPtr);
    keyIsDown = 0;
    WaitSecs(0.2)
    
    while ~keyIsDown
        [keyIsDown,secs,KeyCode] = PsychHID('KbCheck',0);
        if keyIsDown==1
            keyPressed = find(KeyCode);
            switch keyPressed
                case leftKey
                    i=i+1;
                case rightKey
                    if i>1
                        i=i-1;
                    else
                        i=i+1
                    end
                case escapeKey
                    sca
            end
            WaitSecs(0.1)
        end
    end
end
WaitSecs(0.5)

%% TRAINING
done_training=0;
if training == 'y'
    while done_training == 0
        MRITrainingLearningTask3
    end
end

%% Initialize eyetracker and MRI

% Initialise the eye track
if eyetracking
    if Eyelink('IsConnected') == 1
        Eyelink('Shutdown');
    end
    if (Eyelink('initialize') ~= 0)
        error('could not init connection to Eyelink')
    end
    edfFile=[num2str(sub_num),'_1'];%change name max 8char
    Eyelink('OpenFile', edfFile)
    
end

%Init fMRI

% --- Waiting for scanner trigger
% all is ready, wait for trigger than start
if scanning % set the trigger
    
    MR_TTL = 160; % parallel port MR TTL
    % Create object for trigger coming through LPT port (Weizmann Magnet):
    ioObj = io64(); %http://sunburst.usd.edu/~schieber/psyc770/IO32.html
    
    %initialize the inpout32.dll system driver
    status = io64(ioObj);
    address = hex2dec('C031'); % our output port address
    
    fMRI_txt = imread([textPath,'MRI_break.jpg']);
    fMRIInd = Screen('MakeTexture', windowPtr, fMRI_txt);
    Screen('DrawTextures', windowPtr, fMRIInd)
    Screen('Flip', windowPtr);
end

while scanning % wait for trigger
    
    WaitSecs(0.001);
    
    if io64(ioObj,address) == MR_TTL
        TimePoint1MRI=GetSecs;
        break;
    end % wait for TTL
    
    [pressed t_resp_onset keyCode w1] = KbCheck;
    
    if keyCode(escapeKey) % if ESC was pressed, close experiment
        Screen('CloseAll')
        break;
    end
end
t_scanner = Screen('Flip', windowPtr)

%Init eyetracking

if eyetracking %send messege to eyelink
    Eyelink('StartRecording');
    TimePoint1ET = GetSecs;
    status_AG_startTime1 = Eyelink('Message', 'AG_StartTime');
end


%%
startTime = GetSecs;
% preallocate room / define variables
allScreenOrder = zeros(numOfTrials,N);
Response = zeros(numOfTrials,1);
RT = zeros(numOfTrials,1);
helpless = nan(numOfTrials,1);
correctResponse = nan(numOfTrials,1);
WrongKeyTrial = [];
TooSlowTrial= [];
WrongKeyPair = [];
TooSlowPair = [];
reward = zeros(numOfTrials,1);
correct = nan(numOfTrials,1); % correct = choosing rewarding option
subjectChoice = zeros(numOfTrials,1); % with respect to original face order;


WK = 1; %index for wrong key trial
TS = 1; %index for too slow trials
trial = 1;

%% Assigning reward value for each face

%preallocat room

% creating reward magnitude table
pairsValue = changem(pairs,randomValue,originals);

% generate vector of rewards according to probability p and the pairs magnitude.
% probabilities are independent between arms,i.e. - more than one arm can
% result in a reward in every trial
p = ProbabilityOfReward;
pairsValue_ALL = [];
pairs_ALL = [];
R_ALL = [];
originalOrder_ALL = [];
shuffledTrialsOrder_ALL = [];
R1_ALL = [];

numOfTrials = numOfTrials/2;

for i = 1:2 %for each run, create new matrix (pairs, pairsValue, R)and then concatenate
    R1 = zeros(numOfTrials,N);
    R = zeros(numOfTrials,N);
    
    %R1(:,1) = (randsample([-1,1],numOfTrials,true,[1-p, p]))'; %randumize the
    %unexpected trials with p
    
    % randomize the unexpected trial by making semi-random probbaility vector - the naumber of unexpected trial is equal at every quarter.
    tempQ=[ones(ceil(numOfTrials/2*p),1); -1*ones(floor(numOfTrials/2*(1-p)),1)];
    %     R1(:,1) = [Shuffle(tempQ);Shuffle(tempQ)];
    R1(:,1) = [tempQ(randperm(length(tempQ)));tempQ(randperm(length(tempQ)))];
    
    %repeatition for each pair
    rep = numOfTrials/size(pairs,1);
    % multiply the the matrix in the number of repetitions
    pairsValue = repmat(pairsValue,rep,1); % The value of each face
    pairs = repmat(pairs,rep,1); %the stimuli (the number of each morph)
    trials=1:numOfTrials;
    shuffledTrialsOrder = randsample(trials,numOfTrials);
    [~, originalOrder] = sort(shuffledTrialsOrder); % originalOrder are the indices to go back to the original order before shuffeling the trials
    pairsValue = pairsValue(shuffledTrialsOrder,:);
    pairs = pairs(shuffledTrialsOrder,:);
    for t=1:numOfTrials
        if R1(t)==-1
            R(t,:) = pairsValue(t,[2,1]); % reward magnitude after assigning probability
        else
            R(t,:) = pairsValue(t,:); % reward magnitude after assigning probability
        end
        
    end
    % shuffle the trials for each participant
    % ## change this according to Ido's script
    originalOrder_ALL = [originalOrder_ALL,originalOrder];
    shuffledTrialsOrder_ALL = [shuffledTrialsOrder_ALL,shuffledTrialsOrder];
    pairsValue_ALL = [pairsValue_ALL;pairsValue];
    pairs_ALL = [pairs_ALL;pairs];
    R_ALL = [R_ALL;R];
    R1_ALL = [R1_ALL,R1];
end
numOfTrials = numOfTrials*2;
cumulativeReward = initial_pnts;
pairsValue = pairsValue_ALL;
pairs = pairs_ALL;
R = R_ALL;
% ## check if this is correct

%Init onset variables for log
StimOnset = [];
RewardOnset = [];
RectOnset = [];
Fix1Onset = [];
Fix2Onset = [];


%% present fixation cross in the beginning for  sync of MRI
Screen('DrawTextures', windowPtr, fixIndW)
Screen('Flip', windowPtr);
pause(10)

%% Trial loop
while trial <= numOfTrials
    try
        if trial == numOfTrials/2+1
            pause1 = imread([textPath,'break_txt.jpg']);
            Screen('PutImage', windowPtr, pause1);
            Screen('Flip',windowPtr);
            save_to_log
            PsychHID('KbQueueFlush',[], 3);
            while true  %wait for a up arrow keypress to continue
                [event,~] = PsychHID('KbQueueGetEvent',[],600); % collect response - Max 3 seconds%
                key=event.Keycode
                if key==38% check the response is up arrow
                    break
                end
            end
            
            Screen('Flip',windowPtr);
            WaitSecs(0.3);
            
            %Init eyetracker again
            if eyetracking
                if Eyelink('IsConnected') == 1
                    Eyelink('Shutdown');
                end
                if (Eyelink('initialize') ~= 0)
                    error('could not init connection to Eyelink')
                end
            end
            if eyetracking
                edfFile=[num2str(sub_num),'_2'];%change name max 8char
                Eyelink('OpenFile', edfFile)
            end
            
            if scanning
                Screen('DrawTextures', windowPtr, fMRIInd)
                Screen('Flip', windowPtr);
            end
            
            while scanning % wait for trigger
                
                WaitSecs(0.001);
                %Init scanner again
                
                if io64(ioObj,address) == MR_TTL
                    TimePoint2MRI=GetSecs;
                    break;
                end % wait for TTL
                
                [pressed, t_resp_onset, keyCode, w1] = KbCheck;
                
                if keyCode(escapeKey) % if ESC was pressed, close experiment
                    Screen('CloseAll')
                    break;
                end
            end
            t_scanner2 = Screen('Flip', windowPtr);
            
            if eyetracking %send messege to eyelink
                Eyelink('StartRecording');
                TimePoint2ET = GetSecs;
                status_AG_startTime2 = Eyelink('Message', 'AG_StartTime');
            end
            %% present fixation cross in the beginning for  sync of MRI
            Screen('DrawTextures', windowPtr, fixIndW)
            Screen('Flip', windowPtr);
            pause(10)
            
        end
        PsychHID('KbQueueFlush',[], 3); %Flushes all scored and unscored keyboard events from a queue.
        a=GetSecs;
        %% faces stimuli
        NStimuli= 1:N;
        IM = cell(N);
        screenOrder = randsample(NStimuli,N); % shuffle location of stimuli the screen
        allScreenOrder(trial,:) = screenOrder;
        textureIndex = zeros(1,2);
        
        for s=1:N
            IM{s} = imread([facesPath,'originals\' num2str(pairs(trial,NStimuli(screenOrder(s)))),'.jpg']);
            textureIndex(s) = Screen('MakeTexture', windowPtr, IM{s});
        end
        
        % determine 'correct' (rewarding) response, and helpless/not helpless
        % trials
        
        if pairsValue(trial,1)<0 && pairsValue (trial,2)<0
            helpless(trial) = -1; % flag for helpless trials (trials that both options are from the same category) nan - not a helpless trial, -1-punshment vs. punishment, 0-neutral vs. neutral, 1-rewars vs. reward
            correctResponse(trial) = NaN; % no correct response
        elseif pairsValue(trial,1)>0 && pairsValue (trial,2)>0
            helpless(trial) = 1; % flag for helpless trials (trials that both options are from the same category) nan - not a helpless trial, -1-punshment vs. punishment, 0-neutral vs. neutral, 1-rewars vs. reward
            correctResponse(trial) = NaN; % no correct response
        elseif  pairsValue(trial,1)==0 && pairsValue (trial,2)==0
            helpless(trial) = 0;
            correctResponse(trial) = NaN; % no correct response
        else
            [~,I] = max(pairsValue(trial,:));
            correctResponse(trial) = I;
        end
        
        % present stimuli
        Screen('DrawTextures', windowPtr, textureIndex, [] ,locationN');
        [~, StimOnset(trial)] = Screen('Flip', windowPtr);
        if eyetracking %send messege to eyelink
            status_stimOnset = Eyelink('Message', ['trial_',num2str(trial),'_stim_onset']);
        end
        
        PsychHID('KbQueueFlush',[], 3); %Flushes all scored and unscored keyboard events from a queue.
        [event,~] = PsychHID('KbQueueGetEvent',[],viewTime); % collect response - Max 3 seconds%
        %% GET HERE RT ## - event.GetSecs exists
        
        
        % check the response
        if ~isempty(event)
            keypress = event.Keycode;
            switch keypress
                
                case leftKey
                    sel=1;
                    RT(trial) = event.Time - StimOnset(trial); % ##get RT here
                    subjectChoice(trial) = screenOrder(sel);
                    if ~isnan(correctResponse(trial))
                        correct(trial) = (subjectChoice(trial) == correctResponse(trial)); % 0 or 1
                    end
                    Response(trial) = sel;
                    reward(trial) = R(trial,screenOrder(sel))*RewardMagnitude;
                    cumulativeReward = cumulativeReward+reward(trial);
                    Screen('DrawTextures', windowPtr, textureIndex, [] ,locationN');
                    Screen('FrameRect',windowPtr,[237 177 32],locationN(1,:),8)
                    [~, RectOnset(trial)] = Screen('Flip', windowPtr);
                    if eyetracking %send messege to eyelink
                        status_rectOnset = Eyelink('Message', ['trial_',num2str(trial),'_rect_onset']);
                    end
                    pause(viewTime - RT(trial)) % ## changed
                    if feedback~=0 % ## change here
                        %First draw a yellow fixation cross
                        Screen('DrawTextures', windowPtr, fixIndY)
                        [~, Fix1Onset(trial)] = Screen('Flip', windowPtr);
                        if eyetracking %send messege to eyelink
                            status_fix1Onset = Eyelink('Message', ['trial_',num2str(trial),'_fix1_onset']);
                        end
                        pause(fixCrossTime1(trial))
                        
                        %Then draw reward
                        Screen('TextSize', windowPtr,80); %cummulative score in font size 80
                        DrawFormattedText(windowPtr, ['Score: ', num2str(cumulativeReward)],'center',100,[255 255 255]);
                        Screen('TextSize', windowPtr,150); %text score in font size 150
                        if reward(trial) > 0
                            DrawFormattedText(windowPtr, num2str(reward(trial)),'center','center',[0 204 102]);
                        elseif reward(trial) < 0
                            DrawFormattedText(windowPtr, num2str(reward(trial)),'center','center',[220 51 51]);
                        else
                            DrawFormattedText(windowPtr, num2str(reward(trial)),'center','center',[51 153 255]);
                        end
                    end
                    
                    trial=trial+1;
                case rightKey
                    sel=2;
                    RT(trial) = event.Time - StimOnset(trial);
                    subjectChoice(trial) = screenOrder(sel);
                    if ~isnan(correctResponse(trial))
                        correct(trial) = (subjectChoice(trial) == correctResponse(trial)); % 0 or 1
                    end
                    Response(trial) = sel;
                    reward(trial) = R(trial,screenOrder(sel))*RewardMagnitude;
                    cumulativeReward = cumulativeReward+reward(trial);
                    Screen('DrawTextures', windowPtr, textureIndex, [] ,locationN');
                    Screen('FrameRect',windowPtr,[237 177 32],locationN(2,:),8)
                    [~, RectOnset(trial)] = Screen('Flip', windowPtr);
                    if eyetracking %send messege to eyelink
                        status_rectOnset = Eyelink('Message', ['trial_',num2str(trial),'_rect_onset']);
                    end
                    pause(viewTime-RT(trial)) % ##
                    
                    if feedback~=0
                        %First draw a yellow fixation cross
                        Screen('DrawTextures', windowPtr, fixIndY)
                        [~, Fix1Onset(trial)] = Screen('Flip', windowPtr);
                        if eyetracking %send messege to eyelink
                            status_fix1Onset = Eyelink('Message', ['trial_',num2str(trial),'_fix1_onset']);
                        end
                        pause(fixCrossTime1(trial))
                        
                        %Then draw reward
                        Screen('TextSize', windowPtr,80); %cummulative score in font size 80
                        DrawFormattedText(windowPtr, ['Score: ', num2str(cumulativeReward)],'center',100,[255 255 255]);
                        Screen('TextSize', windowPtr,150); % font size 150
                        if reward(trial) > 0
                            DrawFormattedText(windowPtr, num2str(reward(trial)),'center','center',[0 204 102]);
                        elseif reward(trial) < 0
                            DrawFormattedText(windowPtr, num2str(reward(trial)),'center','center',[220 51 51]);
                        else
                            DrawFormattedText(windowPtr, num2str(reward(trial)),'center','center',[51 153 255]);
                        end
                    end
                    
                    trial=trial+1;
                    
                case escapeKey
                    PsychHID('KbQueueFlush',[], 3); %Flushes all scored and unscored keyboard events from a queue.
                    Screen('CloseAll')
                    save_to_log
                    break;
                    
                otherwise % invalid input - punishment / no reward
                    wrongKey = [1502,1511,1513,32,1513,1490,1493,1497];
                    if flipText=='y'
                        wrongKey=flip(wrongKey);
                    end
                    Screen('TextSize', windowPtr,130);
                    DrawFormattedText(windowPtr,wrongKey,'center','center',[220 51 51]); % present reward or punishment (in case of feedback=0 not feedback id presented)
                    WrongKeyTrial(WK) = trial;
                    WrongKeyPair(WK,1:2) = pairs(trial,NStimuli(screenOrder));
                    WK=WK+1;
                    
            end
        else  % in case of no response - the participant gets punishment
            tooSlow = [1504,1490,1502,1512,32,1492,1494,1502,1503,32];
            if flipText=='y'
                tooSlow=flip(tooSlow);
            end
            Screen('TextSize', windowPtr,130);
            DrawFormattedText(windowPtr,tooSlow,'center','center',[220 51 51]);
            TooSlowPair(TS,1:2) = pairs(trial,NStimuli(screenOrder));
            TooSlowTrial(TS) = trial;
            TS=TS+1;
            
        end
        
        [~,RewardOnset(trial)] = Screen('Flip',windowPtr);%display reward
        if eyetracking %send messege to eyelink
            status_rewOnset = Eyelink('Message', ['trial_',num2str(trial),'_rew_onset']);
        end
        pause(rewardTime);
        
        %Last draw white fixation cross
        Screen('DrawTextures', windowPtr, fixIndW)
        [~,Fix2Onset(trial)] = Screen('Flip', windowPtr);
        if eyetracking %send messege to eyelink
            status_fix2Onset = Eyelink('Message', ['trial_',num2str(trial),'_fix2_onset']);
        end
        pause(fixCrossTime2(trial))
        %disp(['the time is: ', num2str(b-a)])
        save_to_log_trial %save the log without closing the eyetracker
    catch ME
        save_to_log %save the log and close the eyetracker
        rethrow(ME)
    end
end

cumulativeReward = sum(reward)+initial_pnts;
accumWinnings = accumWinnings+cumulativeReward;
endTime = GetSecs;
% first screen - winnings in this part
Screen('TextSize',windowPtr,80);
hebWinnings = [1495,1500,1511,32,1494,1492,32,1492,1505,1514,1497,1497,1501,46,32,1505,1498,32,1492,1504,1497,1511,1493,1491,32,1513,1510,1489,1512,1514,32,1489,1495,1500,1511,32,1494,1492,58,32];
if flipText=='y'
    hebWinnings=flip(hebWinnings);
    DrawFormattedText(windowPtr, [double(num2str(cumulativeReward)), hebWinnings ],'center','center',[255 255 255]);
else
    DrawFormattedText(windowPtr, [hebWinnings, double((num2str(cumulativeReward)))],'center','center',[255 255 255]);
end
Screen('Flip',windowPtr);
pause(3);
% second screen - all accumulating winnings
hebAllWinnings = [1502,1505,1508,1512,32,1492,1504,1511,1493,1491,1493,1514,32,1492,1499,1493,1500,1500,32,1513,1510,1489,1512,1514,58,32];
if flipText=='y'
    hebAllWinnings=flip(hebAllWinnings);
    DrawFormattedText(windowPtr, [double(num2str(accumWinnings)), hebAllWinnings],'center','center',[255 255 255]);
else
    DrawFormattedText(windowPtr, [hebAllWinnings, double(num2str(accumWinnings))],'center','center',[255 255 255]);
end
Screen('TextSize', windowPtr,80);
Screen('Flip',windowPtr);
pause(3);

% close keyboard queue
PsychHID('KbQueueRelease');
%sca
save_to_log

end


