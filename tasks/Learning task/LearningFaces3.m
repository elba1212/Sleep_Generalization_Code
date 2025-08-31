function [log, accumWinnings] = LearningFaces3(originals, pairs,instructions, numOfTrials, accumWinnings,N, ProbabilityOfReward, RewardMagnitude,feedback,randomValue,flipText,training)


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

%loading global pathes
global facesPath textPath trainingPath 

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


if ~exist('randomValue','var')
    randomValue = randsample([-1,0,1],length(Originals));
end


%% Initial screen settings:
% Get the screen numbers
screens = Screen('Screens');

% Draw to the external screen if avaliable
screenNumber = max(screens);

% open a black screen
black = BlackIndex(screenNumber);
[windowPtr, windowRect] = Screen('OpenWindow', screenNumber, black);% windowPtr - open display, window windowRect - size of display window

% Screen('TextSize', windowPtr ,68);
% Screen('Preference', 'DefaultFontSize');


% faceDim - size (rectangle) of stimulus
tmp_image=imread([facesPath,'originals\1.jpg']);
faceDim = size(tmp_image,1); % only square stimuli

% compute spatial locations for stimuli
locationN = locN(N,windowRect,faceDim);

% Initialize the keyboard queue to collect resopnse
PsychHID('KbQueueCreate') %Creates a queue for events generated by an input device (keyboard, keypad, mouse, ...).
PsychHID('KbQueueStart') %Starts the queue for input events generated by a device.
PsychHID('KbQueueFlush',[], 3); %Flushes all scored and unscored keyboard events from a queue.

%%
% Set keys
rightKey = KbName('RightArrow'); % this should be the code of the right arrow
leftKey = KbName('leftArrow'); % this should be the code of the left arrow
escapeKey = KbName('Escape'); % KbName('ESCAPE'); % TS
HideCursor()

done_training=0;
if training == 'y'
    while done_training == 0
         TrainingLearningTask3
    end
end


% load and present instructions
inst = imread([textPath,instructions]);
Screen('PutImage', windowPtr, inst);
Screen('Flip',windowPtr);
KbWait([],2); %waits for a new key press
Screen('Flip',windowPtr);
WaitSecs(0.3);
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
R1 = zeros(numOfTrials,N);
R = zeros(numOfTrials,N);

%R1(:,1) = (randsample([-1,1],numOfTrials,true,[1-p, p]))'; %randumize the
%unexpected trials with p

% randomize the unexpected trial by making semi-random probbaility vector - the naumber of unexpected trial is equal at every quarter.
tempQ=[ones(ceil(numOfTrials/4*p),1); -1*ones(floor(numOfTrials/4*(1-p)),1)];
R1(:,1) = [Shuffle(tempQ);Shuffle(tempQ);Shuffle(tempQ);Shuffle(tempQ)];

%repeatition for each pair
rep = numOfTrials/size(pairs,1);
% multiply the the matrix in the number of repetitions
pairsValue = repmat(pairsValue,rep,1); % The value of each face
pairs = repmat(pairs,rep,1); %the stimuli (the number of each morph)
for t=1:numOfTrials 
    if R1(t)==-1
        R(t,:) = pairsValue(t,[2,1]); % reward magnitude after assigning probability
    else
        R(t,:) = pairsValue(t,:); % reward magnitude after assigning probability
    end

end
% shuffle the trials for each participant
trials=1:numOfTrials;
shuffledTrialsOrder = randsample(trials,numOfTrials);
[~, originalOrder] = sort(shuffledTrialsOrder); % originalOrder are the indices to go back to the original order before shuffeling the trials
pairsValue = pairsValue(shuffledTrialsOrder,:);
pairs = pairs(shuffledTrialsOrder,:);
R = R(shuffledTrialsOrder,:);
cumulativeReward = 0;


%% Trial loop
while trial <= numOfTrials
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
    [~, StimOnset] = Screen('Flip', windowPtr);
    PsychHID('KbQueueFlush',[], 3); %Flushes all scored and unscored keyboard events from a queue.
    [event,~] = PsychHID('KbQueueGetEvent',[],3); % collect response - Max 3 seconds%
    
    % check the response
    if ~isempty(event)
        keypress = event.Keycode;
        switch keypress
            
            case leftKey
                sel=1;
                RT(trial) = event.Time - StimOnset;
                subjectChoice(trial) = screenOrder(sel);
                if ~isnan(correctResponse(trial))
                    correct(trial) = (subjectChoice(trial) == correctResponse(trial)); % 0 or 1
                end
                Response(trial) = sel;
                reward(trial) = R(trial,screenOrder(sel))*RewardMagnitude;
                cumulativeReward = cumulativeReward+reward(trial);
                Screen('DrawTextures', windowPtr, textureIndex, [] ,locationN');
                Screen('FrameRect',windowPtr,[237 177 32],locationN(1,:),8)
                Screen('Flip', windowPtr);
                WaitSecs(0.3)
                if feedback~=0
                    Screen('TextSize', windowPtr,40); %cummulative score in font size 40
                    DrawFormattedText(windowPtr, ['Score: ', num2str(cumulativeReward)],'center',100,[255 255 255]);
                    Screen('TextSize', windowPtr,80); %tex score in font size 80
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
                RT(trial) = event.Time - StimOnset;
                subjectChoice(trial) = screenOrder(sel);
                if ~isnan(correctResponse(trial))
                    correct(trial) = (subjectChoice(trial) == correctResponse(trial)); % 0 or 1
               end
                Response(trial) = sel;
                reward(trial) = R(trial,screenOrder(sel))*RewardMagnitude;
                cumulativeReward = cumulativeReward+reward(trial);
                Screen('DrawTextures', windowPtr, textureIndex, [] ,locationN');
                Screen('FrameRect',windowPtr,[237 177 32],locationN(2,:),8)
                Screen('Flip', windowPtr);
                WaitSecs(0.3)
                
                if feedback~=0
                   Screen('TextSize', windowPtr,40); %cummulative score in font size 40
                    DrawFormattedText(windowPtr, ['Score: ', num2str(cumulativeReward)],'center',100,[255 255 255]);
                    Screen('TextSize', windowPtr,80); % font size 80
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
                break;
                
            otherwise % invalid input - punishment / no reward
                wrongKey = [1502,1511,1513,32,1513,1490,1493,1497];
                 if flipText=='y'
                      wrongKey=flip(wrongKey);
                 end
                Screen('TextSize', windowPtr,70);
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
        Screen('TextSize', windowPtr,70);
        DrawFormattedText(windowPtr,tooSlow,'center','center',[220 51 51]);
        TooSlowPair(TS,1:2) = pairs(trial,NStimuli(screenOrder));
        TooSlowTrial(TS) = trial;
        TS=TS+1;
        
    end
    
    Screen('Flip',windowPtr);%display reward
    WaitSecs(1);
    b=GetSecs;
    %disp(['the time is: ', num2str(b-a)])
    
end
cumulativeReward = sum(reward);
accumWinnings = accumWinnings+cumulativeReward;
endTime = GetSecs;
% first screen - winnings in this part
Screen('TextSize',windowPtr,40);
hebWinnings = [1495,1500,1511,32,1494,1492,32,1492,1505,1514,1497,1497,1501,46,32,1505,1498,32,1492,1504,1497,1511,1493,1491,32,1513,1510,1489,1512,1514,32,1489,1495,1500,1511,32,1494,1492,58,32];
 if flipText=='y'
    hebWinnings=flip(hebWinnings);
    DrawFormattedText(windowPtr, [double(num2str(cumulativeReward)), hebWinnings ],'center','center',[255 255 255]);
 else
    DrawFormattedText(windowPtr, [hebWinnings, double((num2str(cumulativeReward)))],'center','center',[255 255 255]);
 end
Screen('Flip',windowPtr);
WaitSecs(3);
% second screen - all accumulating winnings
hebAllWinnings = [1502,1505,1508,1512,32,1492,1504,1511,1493,1491,1493,1514,32,1492,1499,1493,1500,1500,32,1513,1510,1489,1512,1514,58,32];
if flipText=='y'
    hebAllWinnings=flip(hebAllWinnings);
    DrawFormattedText(windowPtr, [double(num2str(accumWinnings)), hebAllWinnings],'center','center',[255 255 255]);
else
DrawFormattedText(windowPtr, [hebAllWinnings, double(num2str(accumWinnings))],'center','center',[255 255 255]);
end
Screen('TextSize', windowPtr,40);
Screen('Flip',windowPtr);
WaitSecs(3);

% close keyboard queue
PsychHID('KbQueueRelease');
%sca

%% generate output save in the original order and not in the shuffeled order
% of trials
log = struct;
log.RT = RT;
log.randomValue = randomValue; %determine wich face will be worth 10 pnts and wich -10 pnts
log.pairs = pairs;
log.pairsValue = pairsValue;
log.reward = reward;
log.response = Response; %this holds the actual key press by the participant - left or right
log.subjectChoice = subjectChoice; % notice - this hold the choice with respect to the original faces order, and not the choice according to location on the screen!
log.correctResponse = correctResponse; % the correct respose that the participant should choose to maximize his point ( with respect to the original faces order, and not the choice according to location on the screen!) 1-left. 2 right, NaN - no correct response 
log.correct = correct;
log.spatialLocations = allScreenOrder;
log.helpless = helpless;% 0-punshment vs. reward, 1-punshment vs. punishment, 2-rewars vs. reward
log.ExpTime = endTime - startTime;
log.faces = originals;
log.cumulativeReward = cumulativeReward;
log.shuffledTrialsOrder = shuffledTrialsOrder'; % The specific order of trials for this participant
log.originalOrder = originalOrder'; % The indices to put in the prameters to organize back in the original order ( [~, originalOrder] = sort(shuffledTrialsOrder) )
log.wrongKeyTrial = WrongKeyTrial;
log.wrongKeyPair = WrongKeyPair;
log.tooSlowTrial = TooSlowTrial;
log.tooSlowPair = TooSlowPair;
log.rewardMagnitude = RewardMagnitude;
log.positiveFace = find(ismember(randomValue,1));
log.neutralFace = find(ismember(randomValue,0));
log.negativeFace = find(ismember(randomValue,-1));

end


