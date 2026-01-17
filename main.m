
clear all 
clc
 %  E2FNMF        MSRC-v5   CiteSeer       Caltech10120       UCI      Wikipedia Prokaryotic         
 % alpha            100,       1,             100,              1,         100,      10
 %  p                 7,       19,              7,              19,          19,      7

load('UCI.mat');
dataname='UCI';  
    
 p=19;
 alpha=1;
 LabelsRatio=0.1;
All_result=[];
 for h=1:20
  opts.maxIter=20; 
  opts.p=p;
  opts.alpha=alpha;
  [idx_labeled,~,~, ~]=sel(Y,LabelsRatio);
  opts.idx_labeled=idx_labeled;
  [~,V_final,testlabel, indices,~] = E2FNMF(X,Y,opts);
  V_final(indices,:)=[];
  [~, label] = max(V_final');
 result =ClusteringEvaluationMetrics(testlabel, label);
 All_result=[All_result; result];
 end
        
mean(All_result,1)
std(All_result,1)

