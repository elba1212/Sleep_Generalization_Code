experiment='MRI';
pathsAnalysis


morphs=1:nMorphs;
%% read the logs
groups='nd';
thresholds=3:0.5:5.5;

for group_idx=1:num_groups %d for day and n for night
    group=groups(group_idx);
    if group=='n'
        subjects=night_subjects;
    elseif group=='d'
        subjects=day_subjects;
    end

    num_subjects=length(subjects);
    for sub=1:num_subjects
        subj=subjects(sub);
        triangles.group(group_idx).subjects(sub) = creatingTriangle(subj,group,nSessions,nMorphs, Repetitions, morphs, experiment);
        %making arrray for later averaging
        for session=1:3
            for face=1:3
                all_triangles(group_idx,sub,session,face,:,:)=triangles.group(group_idx).subjects(sub).session(session).face(face).data;
            end
        end
    end
end
save([dataPath, 'triangles', experiment],'triangles','all_triangles','-v7.3')
%% fit polinom
for group_idx=1:num_groups %d for day and n for night
    group=groups(group_idx);
    if group=='n'
        subjects=night_subjects;
    elseif group=='d'
        subjects=day_subjects;
    end
   
    num_subjects=length(subjects);

    for sub=1:num_subjects
        subj=subjects(sub);
        [fitresults.group(group_idx).subjects(sub), ~] =fit_polinom(subj,group,triangles.group(group_idx).subjects(sub),nSessions,experiment);
    end
end

clear ('triangles', 'all_triangles')
save([dataPath, 'fitresults', experiment],'fitresults','-v7.3')

%% create mask
load([dataPath, 'fitresults', experiment])
for group_idx=1:num_groups; %d for day and n for night
    group=groups(group_idx);
    if group=='n'
        subjects=night_subjects;
    elseif group=='d'
        subjects=day_subjects;
    end
    for sub=1:num_subjects
        subj=subjects(sub);
        for th_idx=1:6
            
            mask_line.group(group_idx).subjects(sub).threshold(th_idx)=create_mask(fitresults.group(group_idx).subjects(sub),subj,thresholds(th_idx),group,nSessions,experiment);
        end
    end
end
clear('fitresults')
%save([dataPath, 'mask_line', experiment],'mask_line','-v7.3')


%%
load([dataPath, 'mask_line', experiment],'mask_line')


for group_idx=1:num_groups; %d for day and n for night
    group=groups(group_idx);
    if group=='n'
        subjects=night_subjects;
    elseif group=='d'
        subjects=day_subjects;
    end
    for sub=1:num_subjects
        subj=subjects(sub);
        %% diffrences between sessions      
        for th_idx=1:6

            differences.group(group_idx).subjects(sub).threshold(th_idx).difference(1).data = mask_line.group(group_idx).subjects(sub).threshold(th_idx).session(2).data-mask_line.group(group_idx).subjects(sub).threshold(th_idx).session(1).data; % after learning-before learning
            differences.group(group_idx).subjects(sub).threshold(th_idx).difference(2).data = mask_line.group(group_idx).subjects(sub).threshold(th_idx).session(3).data-mask_line.group(group_idx).subjects(sub).threshold(th_idx).session(2).data; % after sleep-after learning
            differences.group(group_idx).subjects(sub).threshold(th_idx).difference(3).data = mask_line.group(group_idx).subjects(sub).threshold(th_idx).session(3).data-mask_line.group(group_idx).subjects(sub).threshold(th_idx).session(1).data; % after sleep-before learning

            f=figure('units','normalized','outerposition',[0 0 1 0.5]);
            cmap= [0.75, 0.75, 0.75; 0.85, 0.325, 0.098; 0.929, 0.694, 0.125];
            titles={'(after learning)-(before learning)', '(after sleep)-(after learning)','(after sleep)-(before learning)'};
            for pl=1:3
                diff_temp=differences.group(group_idx).subjects(sub).threshold(th_idx).difference(pl).data;
                diff_temp(diff_temp>0)=2;
                diff_temp(diff_temp<0)=3;
                subplot(1,3,pl)
                [l,hidden_h]=plot_image(diff_temp,cmap);
                title(titles{pl})
            end

            if group=='n'
                gr='night';
            elseif group== 'd'
                gr='day';
            end

            sgtitle(['Subject: ', num2str(subj), ', Group: ', gr, ' Threshold: ',num2str(thresholds(th_idx))])
            legend(hidden_h, {'no difference', 'after>before','after<before'},'position',[0.91,0.79,0.08,0.07] )
            saveas(f,[figuresPath, 'differences_triangles\', gr, '\threshold=',num2str(thresholds(th_idx)),'\' num2str(subj)],'tiff')
            exportgraphics(f,[figuresPath, 'differences_triangles\', gr, '\threshold=',num2str(thresholds(th_idx)),'\' num2str(subj),'.eps'],'BackgroundColor','none','ContentType','vector');
            saveas(f,[figuresPath, 'differences_triangles\', gr, '\threshold=',num2str(thresholds(th_idx)),'\' num2str(subj)],'fig')
            close all
        end
    end
end

save([dataPath, 'mask_line', experiment],'mask_line','-v7.3')
save([dataPath, 'differences', experiment],'differences','-v7.3')
clear('differences')

%% after triangles with before-lines ontop
for group_idx=1:num_groups %d for day and n for night
    group=groups(group_idx);
    if group=='n'
        subjects=night_subjects;
    elseif group=='d'
        subjects=day_subjects;
    end
    for sub=1:num_subjects
        for th_idx=1:6
            subj=subjects(sub);
            f=figure('units','normalized','outerposition',[0 0 1 0.5]);

            cmap= [[0.75 0.75 0.75];[0.1961 0.1961 0.8627]; [0.9255 0 0.6157];[0 0.8 0.4]];

            subplot(1,3,1)
            plot_image(mask_line.group(group_idx).subjects(sub).threshold(th_idx).session(2).data,cmap)
            hold on
            [~,c]=contour(mask_line.group(group_idx).subjects(sub).threshold(th_idx).session(1).data,'w--');
            c.LineWidth = 2;
            hold off
            title('colors: after learning, lines: before learning')


            subplot(1,3,2)
            plot_image(mask_line.group(group_idx).subjects(sub).threshold(th_idx).session(3).data,cmap)
            hold on
            [~,c]=contour(mask_line.group(group_idx).subjects(sub).threshold(th_idx).session(2).data,'w--');
            c.LineWidth = 2;
            hold off
            title('colors: after sleep, lines: after learning')


            subplot(1,3,3)
            plot_image(mask_line.group(group_idx).subjects(sub).threshold(th_idx).session(3).data,cmap)
            hold on
            [~,c]=contour(mask_line.group(group_idx).subjects(sub).threshold(th_idx).session(1).data,'w--');
            c.LineWidth = 2;
            hold off
            title('colors: after sleep, lines: before learning')


            sgtitle(['Subject: ', num2str(subj), ', Group: ', gr, ' Threshold: ',num2str(thresholds(th_idx))])
            saveas(f,[figuresPath 'color_and_lines_triangles\', gr, '\threshold=',num2str(thresholds(th_idx)),'\' num2str(subj)],'tiff')
            saveas(f,[figuresPath 'color_and_lines_triangles\', gr, '\threshold=',num2str(thresholds(th_idx)),'\' num2str(subj)],'epsc')

            close all
        end
    end
end
% %% devide each vertex to half
% load('triangle_halfs.mat')
% for group_idx=1:num_groups; %d for day and n for night
%     group=groups(group_idx);
%     if group=='n'
%         subjects=night_subjects;
%     elseif group=='d'
%         subjects=day_subjects;
%     end
%     for sub=1:num_subjects
%         subj=subjects(sub);
%         f=figure('units','normalized','outerposition',[0 0 1 0.5]);
%         for session=1:3
%             subplot(1,3,session)
%             for th_idx=1:6
% 
%                 f1=mask_line.group(group_idx).subjects(sub).threshold(th_idx).session(session).data(:,:);
%                 mask_line_halfs_temp=nan(size(f1)); mask_line_halfs_temp(~isnan(f1))=1; %triangle outline - nans outside the triangle, 1 within
% 
%                 %Neg(pos)-negative vertex, to the direction of the positive half
%                 neg_shape=f1; neg_shape(neg_shape~=2)=0; % mask for the neg vertex
%                 temp_shape=neg_shape.*mask_neg;
%                 mask_line_halfs_temp(~isnan(temp_shape) & temp_shape~=0)=2;
%                 %Neg(neat)-negative vertex, to the direction of the neutral half
%                 temp_shape=neg_shape.*mask_neg2;
%                 mask_line_halfs_temp(~isnan(temp_shape) & temp_shape~=0)=3;
% 
%                 %Pos(neg)-positive vertex, to the direction of the negative half
%                 pos_shape=f1; pos_shape(pos_shape~=3)=0; % mask for the neg vertex
%                 temp_shape=pos_shape.*mask_pos;
%                 mask_line_halfs_temp(~isnan(temp_shape) & temp_shape~=0)=4;
%                 %Pos(neat)-positive vertex, to the direction of the neutral half
%                 temp_shape=pos_shape.*mask_pos2;
%                 mask_line_halfs_temp(~isnan(temp_shape) & temp_shape~=0)=5;
% 
%                 %Neut(neg)-Neutral vertex, to the direction of the negative half
%                 neut_shape=f1; neut_shape(neut_shape~=4)=0; % mask for the neg vertex
%                 temp_shape=neut_shape.*mask_neut;
%                 mask_line_halfs_temp(~isnan(temp_shape) & temp_shape~=0)=6;
%                 %Neut(neat)-Neutral vertex, to the direction of the positive half
%                 temp_shape=neut_shape.*mask_neut2;
%                 mask_line_halfs_temp(~isnan(temp_shape) & temp_shape~=0)=7;
% 
% 
%                 cmap= [[0.75 0.75 0.75]; [0 0.502 1]; [0 0.2039 0.7765]; [1 0.2 0.6]; [0.6863 0 0.3333]; [0.2 1 0.2]; [0.0392 0.6078 0.0392]];
%                 plot_image(mask_line_halfs_temp,cmap);
% 
%                 mask_line_halfs.group(group_idx).subjects(sub).threshold(th_idx).session(session).data(:,:)=mask_line_halfs_temp;
% 
%                 if group=='n'
%                     gr='night';
%                 elseif group== 'd'
%                     gr='day';
%                 end
% 
%                 title(['Session: ', num2str(session)])
%             end
%         end
%         sgtitle(['Subject: ', num2str(subj), ', Group: ', gr, ' Threshold: ',num2str(thresholds(th_idx))])
% 
%         saveas(f,[figuresPath 'masked_half_vertex_triangles\', gr, '\threshold=',num2str(thresholds(th_idx)),'\' num2str(subj)],'tiff')
%         saveas(f,[figuresPath 'masked_half_vertex_triangles\', gr, '\threshold=',num2str(thresholds(th_idx)),'\' num2str(subj)],'epsc')
%         close all
%     end
% end
% clear('mask_line')
% save([dataPath, 'mask_line_halfs', experiment],'mask_line_halfs','-v7.3')
% 
% 
% %% diffrences of halfs between sessions
% for group_idx=1:num_groups %d for day and n for night
%     group=groups(group_idx);
%     if group=='n'
%         subjects=night_subjects;
%     elseif group=='d'
%         subjects=day_subjects;
%     end
%     for sub=1:num_subjects
%         subj=subjects(sub);
%         for th_idx=1:6
%             differences_halfs.group(group_idx).subjects(sub).threshold(th_idx).difference(1).data = mask_line_halfs.group(group_idx).subjects(sub).threshold(th_idx).session(2).data-mask_line_halfs.group(group_idx).subjects(sub).threshold(th_idx).session(1).data; % after learning-before learning
%             differences_halfs.group(group_idx).subjects(sub).threshold(th_idx).difference(2).data = mask_line_halfs.group(group_idx).subjects(sub).threshold(th_idx).session(3).data-mask_line_halfs.group(group_idx).subjects(sub).threshold(th_idx).session(2).data; % after sleep-after learning
%             differences_halfs.group(group_idx).subjects(sub).threshold(th_idx).difference(3).data = mask_line_halfs.group(group_idx).subjects(sub).threshold(th_idx).session(3).data-mask_line_halfs.group(group_idx).subjects(sub).threshold(th_idx).session(1).data; % after sleep-before learning
%         end
%     end
% end
% clear('mask_line_halfs')
% 
% save([dataPath, 'differences_halfs', experiment],'differences_halfs','-v7.3')
% clear('differences_halfs')


%%%%%%%%%%%%%%%%%%%%%%
%% AVERAGED RESULTS %%
%%%%%%%%%%%%%%%%%%%%%%

discriminationAnalysisElla_AveragedResults_light