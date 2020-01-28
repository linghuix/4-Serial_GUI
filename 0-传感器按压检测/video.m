% % 按键顺序的图形化展示

load('data.mat')
loops = size(y,2)

%     for j = 1:1:loops
%         % fprintf('frame %d\n',round(j));
%         imshow(imresize(after(:,:,j)-AAA,50,'nearest'),[100 300]); 
%         drawnow limitrate         
%     end
for j = 1:10:loops
%         fprintf('frame %d\n',round(j));
    imshow(imresize(after(:,:,j),50,'nearest'),[100 200]); 
    drawnow limitrate         
end