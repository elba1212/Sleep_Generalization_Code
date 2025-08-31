if strcmp(experiment,'MRI')
    % MRI:
    global  analysisPath  fullLogPath dataPath figuresPath MRIanalyisisPath qestioniers_file
    analysisPath = fileparts(fileparts(cd));
    fullLogPath = [analysisPath 'tasks\stimuli_and_log\Log\'];
    dataPath =[analysisPath 'data\MRI\'];
    figuresPath =[analysisPath, 'figures\MRI\'];

    night_subjects =  [1133];
    day_subjects =  [1220];
    num_groups = 2;
    nSessions = 3;
    nMorphs =66;
    Repetitions =6;


end