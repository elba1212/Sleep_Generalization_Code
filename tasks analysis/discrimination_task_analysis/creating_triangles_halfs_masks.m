f1=mask_line.group(group_idx).subjects(sub).threshold(th_idx).session(session).data;
x=[0,size(f1,2),size(f1,2)]; %[0,2001,2001]
y=[size(f1,1),size(f1,1)-round(size(f1,2)/(2*cos(pi/6))),size(f1,1)]; %[1733,572,1733]
mask_neg=poly2mask(x,y,size(f1,1),size(f1,2));


x=[size(f1,2),0,0];%[2001,0,0];
y=[size(f1,1),size(f1,1)-round(size(f1,2)/(2*cos(pi/6))),size(f1,1)];%[1733,512,1733];
mask_pos=poly2mask(x,y,size(f1,1),size(f1,2));


x=[size(f1,2)/2,size(f1,2)/2,0,0]; %[1005.5,1005.5,0,0];
y=[0,size(f1,1),size(f1,1),0]; %[0,1733,1733,0];
mask_neut=poly2mask(x,y,size(f1,1),size(f1,2));

% invert images
mask_neg2=changem(mask_neg,[1 0],[0 1]);
mask_pos2=changem(mask_pos,[1 0],[0 1]);
mask_neut2=changem(mask_neut,[1 0],[0 1]);

save('triangle_halfs', 'mask_neg', 'mask_pos', 'mask_neut', 'mask_neg2', 'mask_pos2', 'mask_neut2')

figure;
subplot(1,3,1);imshow(mask_neg);
subplot(1,3,2);imshow(mask_pos);
subplot(1,3,3);imshow(mask_neut);