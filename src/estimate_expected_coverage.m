%function expCov = estimate_expected_coverage(n, ei, ej, m, S, q, MC)
% Expected number of observed nodes under edge failures (survival prob q)

%S = unique(S(:));
%expCov = 0;

%for t = 1:MC
   % Afail = sample_failed_adjacency(n, ei, ej, m, q);
    %obs = power_observed_from_S(Afail, S);
    %expCov = expCov + nnz(obs);
%end

%expCov = expCov / MC;
%end

function [expCov, expDriver] = estimate_expected_coverage(n, ei, ej, m, S, q, MC)
% expCov    = expected observed nodes for PDS under failures
% expDriver = expected driver ratio (SC) after random orientation each trial

expCov = 0;
sumDriver = 0;

for t = 1:MC
    Afail = sample_failed_adjacency(n, ei, ej, m, q);

    % ---- PDS ----
    obs = power_observed_from_S(Afail, S);
    expCov = expCov + nnz(obs);

    % ---- SC ----
    Adir = orient_random_directed(Afail);
   % sumDriver = sumDriver + sc_driver_ratio(Adir);
    sumDriver = sumDriver + sc_driver_ratio_hk(Adir);
end

expCov = expCov / MC;
expDriver = sumDriver / MC;

end
