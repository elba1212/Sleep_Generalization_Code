%%%%%%%%%%%%%%%%%%%%%%
%% AVERAGED RESULTS %%
%%%%%%%%%%%%%%%%%%%%%%
experiment='MRI';
pathsAnalysis
load ([dataPath, 'triangles', experiment, '.mat'], '-mat', 'all_triangles')

faces_titles= {'negative face', 'positive face', 'neutral face'};


if strcmp(experiment, 'ichilov')
    nSessions = 2;
    load('morphs_ichilov.mat') % If it is on the limited 27 morphs version
    nMorphs =27;
    Repetitions =8;
else
    nSessions = 3;
    nMorphs =66;
    Repetitions =6;

end


groups='nd';
for group_idx=1:num_groups %d for day and n for night
    group=groups(group_idx);
    if group=='n'
        gr='night';
    elseif group=='d'
        gr='day';
    end
    
    mean_triangle_ar=squeeze(nanmean(squeeze(all_triangles(group_idx,:,:,:,:,:)),1));
    f=figure;
    spot=0;
    for session=1:3
        for face=1:3
            spot=spot+1;
            subplot(3,3,spot)
            p=imagesc(squeeze(mean_triangle_ar(session,face,:,:)));
            set(p,'alphadata',~isnan(squeeze(mean_triangle_ar(session,face,:,:))))
            title(faces_titles{face})
            mean_triangle.group(group_idx).session(session).face(face).data = squeeze(mean_triangle_ar(session,face,:,:));
        end
    end
    saveas(f,[figuresPath, 'rotated triangles\', gr, '\', 'averaged'],'tiff')
    saveas(f,[figuresPath, 'rotated triangles\', gr, '\', 'averaged'],'fig')
    saveas(f,[figuresPath, 'rotated triangles\', gr, '\', 'averaged'],'svg')
    exportgraphics(f,[figuresPath, 'rotated triangles\', gr, '\', 'averaged.eps'],'BackgroundColor','none','ContentType','vector');

    [fitresults_sub_averaged.group(group_idx), gof_sub] =fit_polinom('averaged',group,mean_triangle.group(group_idx),nSessions);
    
    th_idx=0;
    for threshold=4%:0.5:6
        th_idx=th_idx+1;
        mask_line_averaged.group(group_idx).threshold(th_idx)=create_mask(fitresults_sub_averaged.group(group_idx),'averaged',threshold,group,nSessions,experiment);
        
        % differences
        differences_averaged.group(group_idx).th_idx(th_idx).difference(1).data=mask_line_averaged.group(group_idx).threshold(th_idx).session(2).data(:,:)-mask_line_averaged.group(group_idx).threshold(th_idx).session(1).data(:,:); % after learning-before learning
        differences_averaged.group(group_idx).th_idx(th_idx).difference(2).data=mask_line_averaged.group(group_idx).threshold(th_idx).session(3).data(:,:)-mask_line_averaged.group(group_idx).threshold(th_idx).session(2).data(:,:); % after sleep-after learning
        differences_averaged.group(group_idx).th_idx(th_idx).difference(3).data=mask_line_averaged.group(group_idx).threshold(th_idx).session(3).data(:,:)-mask_line_averaged.group(group_idx).threshold(th_idx).session(1).data(:,:); % after sleep-before learning
        f=figure('units','normalized','outerposition',[0 0 1 0.5]);
        cmap= [0.75, 0.75, 0.75; 0.85, 0.325, 0.098; 0.929, 0.694, 0.125];
        titles={'(after learning)-(before learning)', '(after sleep)-(after learning)','(after sleep)-(before learning)'};
        for pl=1:3
            diff_temp=differences_averaged.group(group_idx).th_idx(th_idx).difference(pl).data;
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
        
        sgtitle(['avereged differences', ', Group: ', gr, ' Threshold: ',num2str(threshold)])
        legend(hidden_h, {'no difference', 'after>before','after<before'},'position',[0.91,0.79,0.08,0.07] )
        saveas(f,[figuresPath, 'differences_triangles\', gr, '\threshold=',num2str(threshold),'\averaged differences'],'tiff')
        saveas(f,[figuresPath, 'differences_triangles\', gr, '\threshold=',num2str(threshold),'\averaged differences'],'fig')
      saveas(f,[figuresPath, 'differences_triangles\', gr, '\threshold=',num2str(threshold),'\averaged differences'],'svg')
        exportgraphics(f,[figuresPath, 'differences_triangles\', gr, '\threshold=',num2str(threshold),'\averaged differences.eps'],'BackgroundColor','none','ContentType','vector');

        close all
        
        
        
        %% after triangles with before lines ontop
        f=figure('units','normalized','outerposition',[0 0 1 0.5]);
        cmap= [[0.75 0.75 0.75];[0.1961 0.1961 0.8627]; [0.9255 0 0.6157];[0 0.8 0.4]];

        subplot(1,3,1)
        plot_image(mask_line_averaged.group(group_idx).threshold(th_idx).session(2).data(:,:),cmap)
        hold on
        [~,c]=contour(mask_line_averaged.group(group_idx).threshold(th_idx).session(1).data(:,:),'w--');
        c.LineWidth = 2;
        hold off
        title('colors: after learning, lines: before learning')
        
        
        subplot(1,3,2)
        plot_image(mask_line_averaged.group(group_idx).threshold(th_idx).session(3).data(:,:),cmap)
        hold on
        [~,c]=contour(mask_line_averaged.group(group_idx).threshold(th_idx).session(2).data(:,:),'w--');
        c.LineWidth = 2;
        hold off
        title('colors: after sleep, lines: after learning')
        
        
        subplot(1,3,3)
        plot_image(mask_line_averaged.group(group_idx).threshold(th_idx).session(3).data(:,:),cmap)
        hold on
        [~,c]=contour(mask_line_averaged.group(group_idx).threshold(th_idx).session(1).data(:,:),'w--');
        c.LineWidth = 2;
        hold off
        title('colors: after sleep, lines: before learning')
        
        
        sgtitle(['mean, Group: ', gr, ' Threshold: ',num2str(threshold)])
        saveas(f,[figuresPath 'color_and_lines_triangles\', gr, '\threshold=',num2str(threshold),'\averaged'],'tiff')
        saveas(f,[figuresPath 'color_and_lines_triangles\', gr, '\threshold=',num2str(threshold),'\avereged'],'fig')
        exportgraphics(f,[figuresPath 'color_and_lines_triangles\', gr, '\threshold=',num2str(threshold),'\avereged.eps'],'BackgroundColor','none','ContentType','vector');


        
        %% devide each vertex to half
        load('triangle_halfs.mat')
      
        f=figure('units','normalized','outerposition',[0 0 1 0.5]);
        for session=1:3
            subplot(1,3,session)
            
            f1=mask_line_averaged.group(group_idx).threshold(th_idx).session(session).data(:,:);
            mask_line_halfs_temp=nan(size(f1)); mask_line_halfs_temp(~isnan(f1))=1; %triangle outline - nans outside the triangle, 1 within
            
            %Neg(pos)-negative vertex, to the direction of the positive half
            neg_shape=f1; neg_shape(neg_shape~=2)=0; % mask for the neg vertex
            temp_shape=neg_shape.*mask_neg;
            mask_line_halfs_temp(~isnan(temp_shape) & temp_shape~=0)=2;
            %Neg(neat)-negative vertex, to the direction of the neutral half
            temp_shape=neg_shape.*mask_neg2;
            mask_line_halfs_temp(~isnan(temp_shape) & temp_shape~=0)=3;
            
            %Pos(neg)-positive vertex, to the direction of the naegative half
            pos_shape=f1; pos_shape(pos_shape~=3)=0; % mask for the neg vertex
            temp_shape=pos_shape.*mask_pos;
            mask_line_halfs_temp(~isnan(temp_shape) & temp_shape~=0)=4;
            %Pos(neat)-positive vertex, to the direction of the neutral half
            temp_shape=pos_shape.*mask_pos2;
            mask_line_halfs_temp(~isnan(temp_shape) & temp_shape~=0)=5;
            
            %Neut(neg)-Neutral vertex, to the direction of the naegative half
            neut_shape=f1; neut_shape(neut_shape~=4)=0; % mask for the neg vertex
            temp_shape=neut_shape.*mask_neut;
            mask_line_halfs_temp(~isnan(temp_shape) & temp_shape~=0)=6;
            %Neut(neat)-Neutral vertex, to the direction of the positive half
            temp_shape=neut_shape.*mask_neut2;
            mask_line_halfs_temp(~isnan(temp_shape) & temp_shape~=0)=7;
            
            
            cmap=[[1 1 1 ];[0.75 0.75 0.75]; [0 0.502 1]; [0 0.2039 0.7765]; [1 0.2 0.6]; [0.6863 0 0.3333]; [0.2 1 0.2]; [0.0392 0.6078 0.0392]];
%             plot_image(mask_line_halfs_temp,cmap);
            image( uint8(mask_line_halfs_temp) );
            colormap( cmap )
            mask_line_halfs_avereged.group(group_idx).subjects(1).threshold(th_idx).session(session).data(:,:)=mask_line_halfs_temp;
            
            if group=='n'
                gr='night';
            elseif group== 'd'
                gr='day';
            end
            
            title(['Session: ', num2str(session)])
        end
        sgtitle(['mean', ', Group: ', gr, ' Threshold: ',num2str(threshold)])
        
        saveas(f,[figuresPath 'masked_half_vertex_triangles\', gr, '\threshold=',num2str(threshold),'\avereged'],'tiff')
        saveas(f,[figuresPath 'masked_half_vertex_triangles\', gr, '\threshold=',num2str(threshold),'\averaged'],'fig')
        saveas(f,[figuresPath 'masked_half_vertex_triangles\', gr, '\threshold=',num2str(threshold),'\averaged'],'svg')
        exportgraphics(f,[figuresPath 'masked_half_vertex_triangles\', gr, '\threshold=',num2str(threshold),'\averaged.eps'],'BackgroundColor','none','ContentType','vector');


        
    end
    
    close all

end
save([dataPath, 'triangles_parameters_3sessions_', experiment],'mean_triangle','fitresults_sub_averaged','mask_line_averaged','differences_averaged','mask_line_halfs_avereged','-v7.3')

