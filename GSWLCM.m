function  out  = GSWLCM( RGB,Beta,SimThk,wSize )
% SimThk£º Global similarity weights
% wSize£ºImage patch size 
addpath('../');

mysize=size(RGB);
if numel(mysize)>2
  img=rgb2gray(RGB); 
else
    img=RGB;
end

patch = wSize;  
%------------------------1.Candidate seed extraction-------------------
[row,col] = size(img);
preImg = RLCM( img ); 
kw=0.2;
preImg(preImg<0)=0;
tar_thres=mean(preImg(:))+kw*std2(preImg);

[tar_rows,tar_cols]=find(preImg>tar_thres);
tar_val=zeros(size(tar_rows));%Find the candidate seeds
for i=1:size(tar_rows,1)
    tar_val(i)=preImg(tar_rows(i),tar_cols(i));
end
Local=[tar_rows,tar_cols,tar_val];
Local=sortrows(Local,-3);%Sort the seeds according to the coinfidence by descend

%----------Maximum value suppression----------
if (~isempty(Local))
    Seeds = Local(1,:);
else 
    Seeds = [];
end
for i = 2 : length(tar_rows)
    current = Local(i,:);
    if (~isempty(find(abs(Seeds(:,1)-current(1))<6, 1)) && ~isempty(find(abs(Seeds(:,2)-current(2))<6, 1)))
        continue;
    end
    Seeds = [Seeds;current];
end

%------------------------2.Global sparsity calculation-------------------
lAdd = 10;  
eMap2 = zeros(row+2*lAdd,col+2*lAdd);  
img = padarray(img,[lAdd lAdd],'both');  

Seeds=Seeds(1:min(20,size(Seeds,1)),:);
Seeds(:,3) = mapminmax(Seeds(:,3)',0,1)';

%-----Normalization------
Num_Candidates=size(Seeds,1); 
Similar_Result = zeros(Num_Candidates,Num_Candidates); 
Hist_Matrix = zeros(256,Num_Candidates);
buffer = [];
for i = 1 : Num_Candidates
        r_pos = Seeds(i,1)+lAdd;
        c_pos = Seeds(i,2)+lAdd;
        eMap2(r_pos,c_pos) = Seeds(i,3);
        subimg = img(r_pos-(patch-1)/2 : r_pos+(patch-1)/2, ...
        c_pos-(patch-1)/2 : c_pos+(patch-1)/2);
    
        %------------Extracting candidate target pixels using RW---------       
        s1x=(patch+1)/2; s1y=(patch+1)/2;
        img_2 = zeros(patch,patch);
        img_2(1,1) = 1;
        img_2(1,s1x) = 1;   
        img_2(1,end) = 1;
        img_2(end,end) = 1;        
        img_2(end,1) = 1;     
        img_2(end,s1x) = 1;
        img_2(s1x,1) = 1;
        img_2(s1x,end) = 1;       
        idx = find(img_2==1);
        
        [X, Y]=size(subimg);  
        [mask,probabilities] = random_walker(subimg,[sub2ind([X Y],s1y,s1x),idx'],1:(size(idx)+1),Beta);             
        subimg = subimg(mask==1);
        %----------------------------------------------------------------
        [h1,n]=imhist(subimg,256);     
        Hist_Matrix(:,i)=h1;   

end
if size(Seeds,1)<10
    out = eMap2(1+lAdd:row+lAdd,1+lAdd:col+lAdd);
    return;
end
c_ready = sum(Hist_Matrix,2); 
total_pixels = sum(Hist_Matrix(:));

kt = c_ready;
window_sz = 5; % Window size
tt = padarray(kt,[window_sz 0],'both','symmetric'); 
for i = 1 : size(c_ready,1)
    kt(i) = sum(tt(i-2+window_sz:i+2+window_sz,1));
end

for i = 1 : Num_Candidates    
        tmp = Hist_Matrix(:,i);  
        d=total_pixels-max(kt(tmp>0));
        Similar_Result(i,1)=d;  
end

%--------Normalization------
Similar_Result(:,1) = mapminmax(Similar_Result(:,1)',SimThk,1)';
for i = 1 : Num_Candidates
        r_pos = Seeds(i,1)+lAdd;  
        c_pos = Seeds(i,2)+lAdd;
        eMap2(r_pos,c_pos)=Seeds(i,3)*Similar_Result(i,1);  
end

out = eMap2(1+lAdd:row+lAdd,1+lAdd:col+lAdd);

end
