clc
clear all
close all

%ST_01013500
%ST_07083000
%ST_11264500

Data=xlsread('Friedman_Test','ST_01013500');


for i=1:size(Data,1)
    for j=2:size(Data,2)
        Difference(i,j-1)=abs(Data(i,1)-Data(i,j));
    end
end

for i=1:size(Difference,1)
    sortDiff(i,:)=sort(Difference(i,:));
end

for i=1:size(Difference,1)
    for j=1:size(Difference,2)
        for k=1:size(sortDiff,2)
            if Difference(i,j)==sortDiff(i,k)
                RankedData(i,j)=k;
            end
        end
    end
end

for j=1:size(RankedData,2)
    R(j)=sum(RankedData(:,j));
    R2(j)=R(j)^2;
end

MeanR=R/size(RankedData,1);
N=size(RankedData,1);
K=size(RankedData,2);
ExpectedValue=N*(1+K)/2;

Chi2=(12/N/K/(K+1))*(sum(R2))-(3*N*(K+1));

df=K-1;
                
    
    
    
    