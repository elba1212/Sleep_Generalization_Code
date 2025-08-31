function [fitresult_sub, gof_sub] =fit_polinom(subj,group,triangles,nSessions, experiment)
%fit polinom to the triangles and save figures
experiment='EEG';
pathsAnalysis
f=figure('units','normalized','outerposition',[0 0 1 1])
idx=0;
for session=1:nSessions
    for face=1:3
        idx=idx+1;
        triangle=triangles.session(session).face(face).data;
        
        [X,Y] = ind2sub(size(triangle), 1:numel(triangle));
        X=X(:);
        Y=Y(:);
        Z=triangle(:);
        
        [fitresult, gof] = createFits(X, Y, Z,session,face,idx,nSessions);
        fitresult_sub.session(session).face(face).data=fitresult{1}
        
        gof_sub.session(session).face(face).data=gof;
        
  
    end
end
if group=='n'
    gr='night';
elseif group== 'd'
    gr='day';
end
sgtitle( ['Subject: ', num2str(subj) ', Group: ', gr])
saveas(f,[figuresPath 'interpolated_triangles\', gr, '\', num2str(subj)],'tiff')
saveas(f,[figuresPath 'interpolated_triangles\', gr, '\', num2str(subj)],'eps')
  close all
end