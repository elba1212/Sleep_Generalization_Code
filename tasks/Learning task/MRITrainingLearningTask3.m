
accumWinningsTr =0;
trainingPairs = [1,2; 2,1; 1,3; 2,1; 2,3; 3,1];
trainingValue = [1 0 -1];
trainingPairsValue = changem(trainingPairs,trainingValue,originals);
trial=1;
numOfTrialsTraining=6;
viewTime = 3;
fixCrossTime3 = px_uniform(1, 4, numOfTrialsTraining+1);
fixCrossTime4 = px_uniform(1, 4, numOfTrialsTraining+1);
fixCrossWhite = imread([textPath,'fixCrossWhite.jpg']);
fixCrossYellow = imread([textPath,'fixCrossYellow.jpg']);
fixIndW= Screen('MakeTexture', windowPtr, fixCrossWhite);
fixIndY= Screen('MakeTexture', windowPtr, fixCrossYellow);



%% Trial loop
while trial <= numOfTrialsTraining
    PsychHID('KbQueueFlush',[], 3); %Flushes all scored and unscored keyboard events from a queue.
    
    %% faces stimuli
    NStimuli= 1:N;
    IM = cell(N);
    textureIndex = zeros(1,2);
    
    for s=1:N
        IM{s} = imread([trainingPath,'originals\' num2str(trainingPairs(trial,s)),'.jpg']);
        textureIndex(s) = Screen('MakeTexture', windowPtr, IM{s});
    end
    
    % present stimuli
    Screen('DrawTextures', windowPtr, textureIndex, [] ,locationN');
    [~, StimOnset] = Screen('Flip', windowPtr);
    PsychHID('KbQueueFlush',[],3); %Flushes all scored and unscored keyboard events from a queue.
    [event,~] = PsychHID('KbQueueGetEvent',[],viewTime); % collect response - Max 3 seconds%
    
    % check the response
    if ~isempty(event)
        keypress = event.Keycode;
        switch keypress
            
            case leftKey
                RT = event.Time - StimOnset;
                reward(trial) = trainingPairsValue(trial,1)*RewardMagnitude;
                accumWinningsTr = accumWinningsTr + reward(trial);
                Screen('DrawTextures', windowPtr, textureIndex, [] ,locationN');
                Screen('FrameRect',windowPtr,[237 177 32],locationN(1,:),8)
                Screen('Flip', windowPtr);
                WaitSecs(viewTime - RT)
                
                if feedback~=0
                    %First draw a yellow fixation cross
                    Screen('DrawTextures', windowPtr, fixIndY)
                    Screen('Flip', windowPtr);
                    WaitSecs(fixCrossTime3(trial))
                    
                    Screen('TextSize', windowPtr,80) %cummulative score in font size 80
                    DrawFormattedText(windowPtr, ['Score: ', num2str(accumWinningsTr)],'center',100,[255 255 255]);
                    Screen('TextSize', windowPtr,150) %tex score in font size 150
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
                RT = event.Time - StimOnset;
                reward(trial) = trainingPairsValue(trial,2)*RewardMagnitude;
                accumWinningsTr = accumWinningsTr + reward(trial);
                Screen('DrawTextures', windowPtr, textureIndex, [] ,locationN');
                Screen('FrameRect',windowPtr,[237 177 32],locationN(2,:),8)
                Screen('Flip', windowPtr);
                WaitSecs(viewTime - RT)
                
                if feedback~=0
                    %First draw a yellow fixation cross
                    Screen('DrawTextures', windowPtr, fixIndY)
                    Screen('Flip', windowPtr);
                    WaitSecs(fixCrossTime3(trial))
                    
                    Screen('TextSize', windowPtr,80) %cummulative score in font size 80
                    DrawFormattedText(windowPtr, ['Score: ', num2str(accumWinningsTr)],'center',100,[255 255 255]);
                    Screen('TextSize', windowPtr,150) %tex score in font size 150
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
                Screen('TextSize', windowPtr,130)
                DrawFormattedText(windowPtr,wrongKey,'center','center',[220 51 51]); % present reward or punishment (in case of feedback=0 not feedback id presented)
                
        end
    else  % in case of no response - the participant gets punishment
        tooSlow = [1504,1490,1502,1512,32,1492,1494,1502,1503,32];
        if flipText=='y'
            tooSlow=flip(tooSlow);
        end
        Screen('TextSize', windowPtr,130)
        DrawFormattedText(windowPtr,tooSlow,'center','center',[220 51 51]);
        
    end
    
    Screen('Flip',windowPtr);%display reward
    WaitSecs(rewardTime);
    % draw a white fixation cross between trials
    Screen('DrawTextures', windowPtr, fixIndW)
    Screen('Flip', windowPtr);
    WaitSecs(fixCrossTime4(trial))
end

% end of training
end_training = imread([textPath, 'training_end.jpg']);
Screen('PutImage', windowPtr, end_training);
Screen('Flip',windowPtr);

PsychHID('KbQueueFlush',[], 3); %Flushes all scored and unscored keyboard events from a queue.
[event,~] = PsychHID('KbQueueGetEvent',[],30); % collect response max 30 sec
    switch event.Keycode
        case rightKey
            done_training = 0;
            
        case leftKey
            done_training = 1;
            
    end



WaitSecs(1)

