function S = greedy_pds_closure(A)
% Greedy chooses node that maximizes increase in observed nodes after closure.

n = size(A,1);
S = [];

% isolated nodes must be in S
deg = sum(A~=0,2);
iso = find(deg==0).';
S = unique([S iso]);

observed = power_observed_from_S(A, S);

inS = false(n,1);
inS(S) = true;

while ~all(observed)
    best_v = 0;
    best_gain = -Inf;
    cur = nnz(observed);

    candidates = find(~inS).';
    for v = candidates
        obs2 = power_observed_from_S(A, [S v]);
        gain = nnz(obs2) - cur;

        if gain > best_gain
            best_gain = gain;
            best_v = v;
        elseif gain == best_gain && best_v~=0
            % tie-break: higher degree
            if deg(v) > deg(best_v)
                best_v = v;
            end
        end
    end

    if best_v == 0
        best_v = find(~observed,1);
    end

    S(end+1) = best_v; %#ok<AGROW>
    inS(best_v) = true;
    observed = power_observed_from_S(A, S);
end

S = unique(S,'stable');
end