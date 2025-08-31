function [l,hidden_h]=plot_image(mat,cmap)    
    l=image(mat);
    set(l,'alphadata',~isnan(mat)) %nans in transparent
    colormap(cmap)
    axis tight
    hold on
    for K = 1 : size(cmap,1)
        hidden_h(K) = surf(uint8(K-[1 1;1 1]), 'edgecolor', 'none');
    end
    hold off
   % uistack(hidden_h, 'bottom');
end
    