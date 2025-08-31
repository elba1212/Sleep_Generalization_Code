function triangles = creatingTriangle(subj,group,nSessions,nMorphs, Repititions, morphs, experiment)
%triangles -[session(1,2,3),face(neg,pos,neu),x,y]
pathsAnalysis

%% parameters
nMorphs =66;
Repetitions =6;
nOriginalFaces =3;
triangle_size =11;

f=figure('units','normalized','outerposition',[0 0 1 1]);

%% check the value of the faces( which face is positive, which is negative and which is neutral
randomValue=load([fullLogPath, num2str(subj),'\learning_' num2str(subj),'_session_1.mat'],'randomValue');
randomValue=randomValue.randomValue;

load('triangle_map.mat')

%find how i need to rotate the triangles in order to get the triangle to always be with the neg,pos,neut faces in the same order
rotatingIdx_temp = strfind(random_value_options,  sprintf('%d', randomValue));
rotatingIdx = find(~cellfun(@isempty,rotatingIdx_temp)); %converting the cell to index
triangle_map=changem(triangle_map,rotating_triangle_map(:,rotatingIdx),rotating_triangle_map(:,1)); %rotate and flip the mtriangle according to the pos/neg/nuet locations of the faces
faces=changem(randomValue,[1 2 3],[-1 1 0]);
%%

for session=1:nSessions
    log=load([fullLogPath, num2str(subj),'\discriminationTest_' num2str(subj),'_session_', num2str(session),'.mat']);
    Responses = log.subjectChoice(log.originalOrder);
    
    trials=repmat((1:nMorphs)',Repetitions,1); %the original trial order
    [~,sortIndex] = sort(trials);
    sortedResponses=Responses(sortIndex);
    
    %countResponses - count the number of choices  for each morph (rows) that corespond to each original face (colom)
    
    for choice=1:nOriginalFaces
        idx=1;
        for morph=1:nMorphs
            count_responses(morph,choice)=sum(sortedResponses(idx:idx+Repetitions-1)==choice);
            idx=idx+Repetitions;
            
        end
    end
    
    %% triangles
    faces_titles= {'negative face', 'positive face', 'neutral face'};
    
    
    for choice=1:nOriginalFaces
        face=faces(choice);
        mat_size=triangle_size+triangle_size-1;
        mat=nan(triangle_size, mat_size); %if the edge of the regular triangle is 11 the size of the matrix is 21*11 to include increments
     
        for morph=1:nMorphs
            real_morph=morphs(morph); % change the number to ichilov morphs
            mat(triangle_map==real_morph)=count_responses(morph,choice);
           
%resize


            triangles.session(session).face(face).data(:,:)=mat;
        end
%place on the subplot
        if session==1;spot=face;
        elseif session==2; spot=face+3;
        elseif session==3; spot=face+6;
        end

        

        subplot(nSessions,nOriginalFaces,spot,'align')
        p = imagesc(mat);
        set(p,'alphadata',~isnan(mat))
        title(faces_titles{face})
        axis square
        grid on
        set(gca,'xtick',[],'ytick',[])
%         if group=='n'
%             colormap(copper)
%         end
        %colorbar
        if session==3 && choice==2
            cb = colorbar('location' , 'southoutside','Position' , [0.24,0.05,0.552,0.0245]);
            cb.Label.String = 'Number of selections';
        end
        
    end
    %string for the title - group
   
    if group=='n'
        gr='night';
    elseif group== 'd'
        gr='day';
    end
end

sgtitle( ['Subject: ', num2str(subj) ', Group: ', gr])
saveas(f,[figuresPath 'rotated triangles\', gr, '\', num2str(subj)],'tiff')
saveas(f,[figuresPath 'rotated triangles\', gr, '\', num2str(subj)],'eps')
  close all
end