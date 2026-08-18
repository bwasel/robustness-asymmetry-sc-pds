function observed = power_observed_from_S(A, S)
% Power Domination closure on UNDIRECTED adjacency matrix A (0/1).
% 1) Domination: observe N[S]
% 2) Propagation: observed v with exactly one unobserved neighbor forces it

n = size(A,1);
observed = false(n,1);

if isempty(S), return; end
S = unique(S(:));
S = S(S>=1 & S<=n);

% Domination N[S]
observed(S) = true;
for k = 1:numel(S)
    observed(find(A(S(k),:)~=0)) = true;
end

% Propagation
changed = true;
while changed
    changed = false;
    obs_nodes = find(observed).';
    for v = obs_nodes
        nb = find(A(v,:)~=0);
        unobs = nb(~observed(nb));
        if numel(unobs)==1
            u = unobs(1);
            if ~observed(u)
                observed(u) = true;
                changed = true;
            end
        end
    end
end
end