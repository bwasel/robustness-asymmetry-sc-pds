function Adir = orient_random_directed(A)
% Randomly orient each undirected edge {i,j} into one direction (i->j or j->i)

n = size(A,1);
Adir = sparse(n,n);

[iu, ju] = find(triu(A,1));     % unique undirected edges only
m = numel(iu);

flip = rand(m,1) < 0.5;
Adir(sub2ind([n n], iu(flip), ju(flip))) = 1;
Adir(sub2ind([n n], ju(~flip), iu(~flip))) = 1;

end