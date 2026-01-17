function [U,V,testlabel, indices,objective] = E2FNMF(X,Y,opts)
 
Obj=[];
k = length(unique(Y));  % class number
n = length(Y);  % sample number
view = length(X);   % view number 
p=opts.p;
alpha=opts.alpha;
 %beta=opts.beta;
maxIter=opts.maxIter; 
indices=opts.idx_labeled;
count=length(opts.idx_labeled);
ind=1:n;
ind(indices)=[];
testlabel=Y(ind);
Y=[Y(indices);testlabel];
 for i=1:view
      temp= X{i};
      X{i}=[temp(indices,:);temp(ind,:)];
 end
 indices=1:count;
 
%construct label indicater matrix C
C= zeros(count,k);
for i = 1:count
    C(i,Y(i))=1;
end
TempX={};
TX=[];
for i=1:view
TempX{i}=NormalizeFea(X{i},1)';
end
 R = mergeMatrices_GroupMeanThenStack(TempX);
 TX=R';
 TX=NormalizeFea(TX,1);

XX=X;
XX{view+1}=TX;

opts.p=p;

W = constructW_PKNM_P(XX,opts.p,1);
m=size(TX,2);
U = rand(m,  k);
V = rand(n,  k);
  
objective=[];
obj=0;
Dw=diag(sum(W,2));
L=Dw-W;
 for iters = 1:maxIter
           V(1:count,:)=C;
           objective(iters) = norm((TX'-U*V'),'fro')^2+alpha*trace(V'*L*V);
           U =U.*(TX'*V)./(U*V'*V+eps);
            V =V.*((TX*U+alpha*W*V )./(V*U'*U+alpha*Dw*V +eps));%  

 
  end
end

% construct similarity matrix with probabilistic k-nearest neighbors. It is a parameter free, distance consistent similarity.
function W = constructW_PKNM_P(X, k, issymmetric)
% X: each column is a data point
% k: number of neighbors
% issymmetric: set W = (W+W')/2 if issymmetric=1
% W: similarity matrix

if nargin < 3
    issymmetric = 1;
end;
if nargin < 2
    k = 5;
end;

view = length(X);
 D=1;
for i=1:view
        dump=L2_distance_1(X{i}', X{i}'); 
         D=D .*(1-exp(-dump)); 
end
 
n=size(X{1},1);

[~, idx] = sort(D, 2); % sort each row

W = zeros(n);
for i = 1:n
    id = idx(i,2:k+2);
    di =  D(i, id) ;
    W(i,id) = (di(k+1)-di)/(k*di(k+1)-sum(di(1:k))+eps);%di;% 
end;

if issymmetric == 1
    W = (W+W')/2;
end;



end


% compute squared Euclidean distance
% ||A-B||^2 = ||A||^2 + ||B||^2 - 2*A'*B
function d = L2_distance_1(a,b)
% a,b: two matrices. each column is a data
% d:   distance matrix of a and b
if (size(a,1) == 1)
  a = [a; zeros(1,size(a,2))]; 
  b = [b; zeros(1,size(b,2))]; 
end

aa=sum(a.*a); bb=sum(b.*b); ab=a'*b; 
d = repmat(aa',[1 size(bb,2)]) + repmat(bb,[size(aa,2) 1]) - 2*ab;

d = real(d);
d = max(d,0);
end
 



 