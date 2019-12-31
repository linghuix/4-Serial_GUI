A = load('data.mat')
Fs = 30                         % Hz

%%选择传感器块
for i = 1:8
    a = [9-i i]
    row = a(1);
    col = a(2);

    % row = 5;
    % col = 4;

    % % index = 1300:1800;
    index = 1:2400
    %%数据加载
%     normal = load('data.mat');
    % index = 1400:2500; normal = load('data.mat');
    normal = load('data.mat');




%     plot(reshape(normal.data(row,col,index),1,length(index)));                  %%数据index选择图
    hold on
    plot(reshape(normal.after(row,col,index),1,length(index)));                 %%滤波数据index选择图

    title('数据index选择图')
end