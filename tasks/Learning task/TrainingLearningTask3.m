
accumWinningsTr =0; 
trainingPairs = [1,2; 2,1; 1,3; 2,1; 2,3; 3,1];
trainingValue = [1 0 -1];
trainingPairsValue = changem(trainingPairs,trainingValue,originals);
trial=1;
numOfTrialsTraiing=6;


%% load and present instructions
inst = imread([textPath,instructions]);
Screen('PutImage', windowPtr, inst);
Screen('Flip',windowPtr);
KbWait([],2); %waits for a new key press
Screen('Flip',windowPtr);
WaitSecs(0.3);

inst_training = imread([textPath, 'ins_training.jpg']);
Screen('PutImage', windowPtr, inst_training);
Screen('Flip',windowPtr);
KbWait([],2); %waits for a new key press
WaitSecs(0.3);
%% Trial loop
while trial <= numOfTrialsTraiing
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
    [event,~] = PsychHID('KbQueueGetEvent',[],3); % collect response - Max 3 seconds%
    
    % check the response
    if ~isempty(event)
        keypress = event.Keycode;
        switch keypress
            
            case leftKey
                reward(trial) = trainingPairsValue(trial,1)*RewardMagnitude;
                accumWinningsTr = accumWinningsTr + reward(trial);
                Screen('DrawTextures', windowPtr, textureIndex, [] ,locationN');
                Screen('FrameRect',windowPtr,[237 177 32],locationN(1,:),8)
                Screen('Flip', windowPtr);
                WaitSecs(0.3)
               if feedback~=0               
                    Screen('TextSize', windowPtr,40) %cummulative score in font size 40
                    DrawFormattedText(windowPtr, ['Score: ', num2str(accumWinningsTr)],'center',100,[255 255 255]);
                    Screen('TextSize', windowPtr,80) %tex score in font size 80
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
                reward(trial) = trainingPairsValue(trial,2)*RewardMagnitude;
                accumWinningsTr = accumWinningsTr + reward(trial);
                Screen('DrawTextures', windowPtr, textureIndex, [] ,locationN');
                Screen('FrameRect',windowPtr,[237 177 32],locationN(2,:),8)
                Screen('Flip', windowPtr);
                WaitSecs(0.3)
                
                if feedback~=0
                   Screen('TextSize', windowPtr,40) %cummulative score in font size 40
                    DrawFormattedText(windowPtr, ['Score: ', num2str(accumWinningsTr)],'center',100,[255 255 255]);
                    Screen('TextSize', windowPtr,80) %tex score in font size 80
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
                Screen('TextSize', windowPtr,70)
                DrawFormattedText(windowPtr,wrongKey,'center','center',[220 51 51]); % present reward or punishment (in case of feedback=0 not feedback id presented)
                
        end
    else  % in case of no response - the participant gets punishment
        tooSlow = [1504,1490,1502,1512,32,1492,1494,1502,1503,32];
         if flipText=='y'
            tooSlow=flip(tooSlow);
         end
        Screen('TextSize', windowPtr,70)
        DrawFormattedText(windowPtr,tooSlow,'center','center',[220 51 51]);
        
    end
    
    Screen('Flip',windowPtr);%display reward
    WaitSecs(1);    
end

 %end of training
    end_training = imread([textPath, 'training_end.jpg']);
    Screen('PutImage', windowPtr, end_training);
    Screen('Flip',windowPtr);
    
    
    % specify key names of interest in the study
    
    keyIsDown = 0;
    while ~keyIsDown
        activeKeys = [KbName('t') KbName('s')];
        RestrictKeysForKbCheck(activeKeys);
        [keyIsDown,~,keyCode,~] = KbCheck;
        if keyIsDown==1
            key=find(keyCode);
            switch key
                case KbName('t')
                    done_training = 0;
                case KbName('s')
                    done_training = 1;
            end
        end
        RestrictKeysForKbCheck([]); % re-enable all keys
    end
