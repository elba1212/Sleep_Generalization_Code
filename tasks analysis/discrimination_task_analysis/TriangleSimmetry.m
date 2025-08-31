function  [h_data,p_data,t_data,triangles]=TriangleSimmetry(data, map)
% this function gets the data from all the participants and checks if the
% triangle is simmetrical (that it is not not simmetrical)
% data should be in this format: (morphs,original faces,participant) and
% each value is the nuber of times the participant chose the original face
% for the specific morph.

%% first we will aligned the vectors (triangles) of each original face to make the relvant vertex to the first number. and transform the data to struct
for s=1:size(data,3)
    temp1 =squeeze(data(:,1,s));
    map1 = squeeze(map(:,1));
    reordered_data (:,1,s)=temp1(map1);

    temp2 = squeeze(data(:,2,:));
    map2 = squeeze(map(:,2));
    reordered_data (:,2,s)= temp2(map2);

    temp3 = squeeze(data(:,3,s));
    map3 = squeeze(map(:,3));
    reordered_data.morph(:).ori (:,3,s)= temp3(map3);
end

%% t tests for every point in the triangle - compares in pairs along the
% subjects

for morph=1:size(reordered_data,1)
      for orig=1:size(reordered_data,2)
          idx=orig;
          triangle1=squeeze(reordered_data(morph,idx,:));
          if (orig+1)>size(reordered_data,2)
              idx=0;
          end
          triangle2=squeeze(reordered_data(morph,idx+1,:));
          [h,p,ci,stats] = ttest(triangle1,triangle2);
          h_data(morph,orig) = h;
          p_data(morph,orig) = p;
          t_data(morph,orig) = stats.tstat;
          
          triangles.morph(morph).triangle(:,orig)= triangle1;
      end
end

%check chi square to see if there is no more then 5% signifact t tests

end

%% compare the mean (across participants) triangles for each face



