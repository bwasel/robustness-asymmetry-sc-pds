function Afail = sample_failed_adjacency(n, ei, ej, m, q)
% Keep each undirected edge with prob q, return adjacency Afail (0/1)

keep = rand(m,1) < q;

if any(keep)
    Afail = sparse([ei(keep); ej(keep)], [ej(keep); ei(keep)], 1, n, n);
    Afail = spones(Afail);
else
    Afail = sparse(n,n);
end

Afail = Afail - diag(diag(Afail)); % no self-loops
end