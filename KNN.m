clc
clear all
close all

%ST_01013500
%ST_07083000
%ST_11264500

tic
Data=xlsread('ST_07083000_Select_Boundary-Removed','Mon_Normal');
select=xlsread('ST_07083000_Select_Boundary-Removed','GP_Select_2');
InTimeseries=size(select,2)+1;
Data(:,1:2) = [];

TestNumber = 126;
TrainNumber = size(Data,1)-TestNumber;
for i=1:InTimeseries-1
    Xtr(:,i)=Data(1:TrainNumber,select(i));
    Xts(:,i)=Data(TrainNumber+1:end,select(i));
end
Ytr = Data(1:TrainNumber,end);
Yts = Data(TrainNumber+1:end,end);

% Example using kNN Regressor
% Generate sample data
X = Xtr;
Y = Ytr;

Xnew = Xts;

k = 5;
metric = 'euclidean';
weights = {'uniform', 'distance'};
for i = 1:2
    mdl = kNNeighborsRegressor(k,metric,weights(i));
    mdl = mdl.fit(X,Y);
    Ypred = mdl.predict(Xnew);
    subplot(2,1,i)
    plot(X,Y,'o',Xnew,Ypred)
    legend('data','prediction')
    title(strcat('kNNeighborsRegressor (k = 5, metric = ''euclidean'', weights = ''', weights(i), ''')'))
end

Ypred=Ypred';


RMSE_test = sqrt(mean((Yts(:)-Ypred(:)).^2));
NSE_test = 1-sum((Yts(:)-Ypred(:)).^2)/sum((Yts(:)-mean(Yts(:))).^2);
R_test = corrcoef(Yts(:),Ypred(:));
R2_test = R_test(1,2)^2;
MAE_test = mean(abs(Yts(:)-Ypred(:)));
toc
%saveas(gca, 'Regression_results', 'png')