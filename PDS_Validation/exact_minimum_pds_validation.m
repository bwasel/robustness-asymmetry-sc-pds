function [S_exact, exactSize, testedSets] = ...
    exact_minimum_pds_validation(A, upperBound)
% ==========================================================
% Computes the exact minimum Power Dominating Set
% using exhaustive search.
%
% A          : Undirected adjacency matrix
% upperBound : Size of the greedy-pruned PDS
%
% S_exact    : Exact minimum PDS
% exactSize  : Size of the exact minimum PDS
% testedSets : Number of candidate sets tested
% ==========================================================

    n = size(A, 1);

    if size(A, 2) ~= n
        error('A must be a square adjacency matrix.');
    end

    if nargin < 2 || isempty(upperBound)
        upperBound = n;
    end

    upperBound = min(max(round(upperBound), 1), n);

    S_exact = [];
    exactSize = NaN;
    testedSets = 0;

    % Search sets in increasing order of size.
    % The first valid set found is therefore optimal.
    for k = 1:upperBound

        combinations = nchoosek(1:n, k);

        for rowIndex = 1:size(combinations, 1)

            S_candidate = combinations(rowIndex, :);
            testedSets = testedSets + 1;

            observed = power_observed_from_S(A, S_candidate);

            if all(observed(:))
                S_exact = S_candidate(:);
                exactSize = k;
                return;
            end
        end
    end

    error(['No valid PDS was found up to the greedy upper bound. ', ...
           'Verify greedy_pds_closure, prune_pds, and ', ...
           'power_observed_from_S.']);
end