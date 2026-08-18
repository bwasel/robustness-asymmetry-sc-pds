function A = generate_connected_er_validation(n, p)
% ==========================================================
% Generates a connected undirected Erdos-Renyi graph G(n,p).
%
% n : Number of nodes
% p : Edge probability
% A : Symmetric adjacency matrix
% ==========================================================

    if ~isscalar(n) || n < 2 || floor(n) ~= n
        error('n must be an integer greater than or equal to 2.');
    end

    if ~isscalar(p) || p <= 0 || p > 1
        error('p must satisfy 0 < p <= 1.');
    end

    maxAttempts = 10000;

    for attempt = 1:maxAttempts

        A = rand(n) < p;

        % Keep upper triangle only.
        A = triu(A, 1);

        % Convert to an undirected symmetric matrix.
        A = A + A.';

        G = graph(A);

        componentLabels = conncomp(G);

        if numel(unique(componentLabels)) == 1
            return;
        end
    end

    error(['Unable to generate a connected ER graph after ', ...
           num2str(maxAttempts), ' attempts.']);
end