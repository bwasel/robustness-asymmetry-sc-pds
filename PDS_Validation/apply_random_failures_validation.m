function Afail = apply_random_failures_validation(A, q)
% ==========================================================
% Applies independent random edge failures.
%
% A     : Original undirected adjacency matrix
% q     : Edge-survival probability
% Afail : Adjacency matrix after failures
%
% Each original edge survives independently with probability q.
% ==========================================================

    n = size(A, 1);

    if size(A, 2) ~= n
        error('A must be a square adjacency matrix.');
    end

    if ~isscalar(q) || q < 0 || q > 1
        error('q must satisfy 0 <= q <= 1.');
    end

    % Obtain each undirected edge only once.
    [row, col] = find(triu(A, 1));

    numberOfEdges = numel(row);

    % Independent survival decisions.
    survives = rand(numberOfEdges, 1) < q;

    survivingRows = row(survives);
    survivingCols = col(survives);

    Afail = sparse(n, n);

    if ~isempty(survivingRows)

        Afail = Afail + sparse( ...
            survivingRows, survivingCols, 1, n, n);

        Afail = Afail + sparse( ...
            survivingCols, survivingRows, 1, n, n);
    end

    Afail = spones(Afail);
end