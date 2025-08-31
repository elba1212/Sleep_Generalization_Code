function mask_line=create_mask(fitresults_sub,subj,threshold,group,nSessions,experiment)
%draw triangle for each session with 3 areas mark on it for selections above threshold for each face 
pathsAnalysis
f=figure('units','normalized','outerposition',[0 0 1 0.5]);
y=1:(10/(round(sqrt(3*2001^2/4))-1)):11; % calculation for the incremint to fix the dimention of the triangle to make it equilateral triangle: y=sqrt(3*2001^2/4) -withpitagoras. number of incremints=10/y-1
x=1:0.01:21;
[y2,x2] = meshgrid(y,x);
for session=1:nSessions
    mask_line.session(session).data = transpose(nan(size(y2)));
    subplot(1,nSessions,session)
    f1 = transpose(fitresults_sub.session(1).face(1).data(y2,x2)); %define for the triangle outline
    temp_mask_line=mask_line.session(session).data(:,:);
    temp_mask_line(~isnan(f1))=1; %triangle outline - nans outside the triangle, 1 within 
  cmap= [[0.75 0.75 0.75];[0.1961 0.1961 0.8627]; [0.9255 0 0.6157];[0 0.8 0.4]];
 %4 distinct colors
    for face =1:3
        f2 = transpose(fitresults_sub.session(session).face(face).data(y2,x2));
        switch face
            case 1
                temp_mask_line(f2>threshold)=2;
            case 2
                temp_mask_line(f2>threshold)=3;
            case 3
                temp_mask_line(f2>threshold)=4;
        end
    end
    [l,hidden_h]=plot_image(temp_mask_line,cmap);
    
    
    
    if group=='n'
        gr='night';
    elseif group== 'd'
        gr='day';
    end
    
    
    title(['Session: ', num2str(session)])
    mask_line.session(session).data(:,:)=temp_mask_line;
end
sgtitle(['Subject: ', num2str(subj), ', Group: ', gr, ' Threshold: ',num2str(threshold)])
legend(hidden_h, {'less than trheshold', 'negative face', 'positive face',   'neutral face'},'location','northeast' )
saveas(f,[figuresPath 'masked_triangles\', gr, '\threshold=',num2str(threshold),'\' num2str(subj)],'tiff')
saveas(f,[figuresPath 'masked_triangles\', gr, '\threshold=',num2str(threshold),'\' num2str(subj)],'fig')
exportgraphics(f,[[figuresPath 'masked_triangles\', gr, '\threshold=',num2str(threshold),'\' num2str(subj)],'.eps'],'BackgroundColor','none','ContentType','vector');


  close all