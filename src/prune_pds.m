function S2 = prune_pds(A, S)
% Remove redundant nodes while keeping full observation.

S2 = unique(S(:).','stable');
for i = numel(S2):-1:1
    trial = S2;
    trial(i) = [];
    obs = power_observed_from_S(A, trial);
    if all(obs)
        S2 = trial;
    end
end
S2 = unique(S2,'stable');
end