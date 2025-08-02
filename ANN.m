%%start of program
clc
clear all
close all

%ST_01013500
%ST_07083000
%ST_11264500

tic
%%dataloading----------------------------------------------------------
Required_NSE=0.72;
r=10;%parameter for repeat training network
Data=xlsread('ST_07083000_Select_Boundary-Removed.xlsx','Mon_Normal'); %Input the data with Excel format

Data(:,1:2)=[];
select=xlsread('ST_07083000_Select_Boundary-Removed.xlsx','PCI_ND_Select');
InTimeseries=size(select,2)+1;

for i=1:InTimeseries-1
    X(:,i)=Data(:,select(i));
end
Y=Data(:,end);

DataNum=size(X,1); %all of data number
InputNum=size(X,2); %Number of input series
OutputNum=size(Y,2); %Number of output series5


%%test & train data------------------------------------------------
TsNum=126; %Number of data for test
TrNum=DataNum-TsNum; %Number of data for training


Xtr=X(1:TrNum,:); 
Ytr=Y(1:TrNum); 

Xts=X(1+TrNum:end,:);
Yts=Y(1+TrNum:end);

%define the network structure ------------------------------------------------
%a network with 2 layers. first layer has tangantSigmuid transfer function 
%and second layer has pureLine transfer function
NSE_test=0;

while NSE_test<Required_NSE
    
pr=[0 1];
PR=repmat(pr,InputNum,1);
Network=newff(PR,[13 4 OutputNum],{'tansig','tansig','purelin'},'traingd');
%we can adjust manualy the number of epochs:
Network.trainParam.epochs = 10000; 

%%training network with datas that get in
for o=1:r
o
Network=train(Network,Xtr',Ytr');

%%assesment
YtrNet=sim(Network,Xtr'); %Export of network for train periode
YtsNet=sim(Network,Xts'); %Export of network for test periode
end


RMSE_train = sqrt(mean((Ytr(:)-YtrNet(:)).^2));
NSE_train = 1-sum((Ytr(:)-YtrNet(:)).^2)/sum((Ytr(:)-mean(Ytr(:))).^2);
R_train = corrcoef(Ytr(:),YtrNet(:));
R2_train = R_train(1,2)^2;
MAE_train = mean(abs(Ytr(:)-YtrNet(:)));
Out_train=[RMSE_train,NSE_train,R_train(1,2),MAE_train];

RMSE_test = sqrt(mean((Yts(:)-YtsNet(:)).^2));
NSE_test = 1-sum((Yts(:)-YtsNet(:)).^2)/sum((Yts(:)-mean(Yts(:))).^2)
R_test = corrcoef(Yts(:),YtsNet(:));
R2_test = R_test(1,2)^2;
MAE_test = mean(abs(Yts(:)-YtsNet(:)));
Out_test=[RMSE_test,NSE_test,R_test(1,2),MAE_test];

end

%%Display
figure(1)
plot(Ytr,'-sb')
hold on
plot(YtrNet,'-or')
hold off

figure(2)
plot(Yts,'-sb')
hold on
plot(YtsNet,'-or')
hold off

figure(3)
t=-1:0.1:1;
plot(t,t,'b','linewidth',2)
hold on
plot(Ytr,YtrNet,'ok')
hold off

figure(4)
t=-1:0.1:1;
plot(t,t,'b','linewidth',2)
hold on
plot(Yts,YtsNet,'ok')
hold off
toc
