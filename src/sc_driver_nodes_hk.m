function [drivers, driver_ratio] = sc_driver_nodes_hk(Adir)
% Returns driver nodes for structural controllability (Lin) using Hopcroft–Karp.
% Drivers = unmatched nodes on RIGHT side (i.e., columns) in max bipartite matching.

n = size(Adir,1);
[i,j] = find(Adir);           % edges i -> j

% Build adjacency list from left nodes to right nodes
adj = cell(n,1);
for k = 1:numel(i)
    adj{i(k)}(end+1) = j(k); %#ok<AGROW>
end

% Hopcroft–Karp
pairU = zeros(n,1);   % matched v for u (left)
pairV = zeros(n,1);   % matched u for v (right)
dist  = zeros(n,1);

INF = 1e9;

bfs = @() hk_bfs();
dfs = @(u) hk_dfs(u);

matching = 0;
while bfs()
    for u = 1:n
        if pairU(u)==0
            if dfs(u)
                matching = matching + 1;
            end
        end
    end
end

% Unmatched right nodes are driver nodes
drivers = find(pairV==0);
if isempty(drivers)
    drivers = 1;   % choose any node (e.g., node 1)
end
driver_ratio = numel(drivers)/n;

    function ok = hk_bfs()
        Q = zeros(n,1); head = 1; tail = 0;
        for u = 1:n
            if pairU(u)==0
                dist(u) = 0;
                tail = tail + 1; Q(tail)=u;
            else
                dist(u) = INF;
            end
        end

        ok = false;
        while head <= tail
            u = Q(head); head = head + 1;
            for v = adj{u}
                u2 = pairV(v);
                if u2==0
                    ok = true;
                elseif dist(u2)==INF
                    dist(u2) = dist(u) + 1;
                    tail = tail + 1; Q(tail)=u2;
                end
            end
        end
    end

    function found = hk_dfs(u)
        found = false;
        for v = adj{u}
            u2 = pairV(v);
            if u2==0 || (dist(u2)==dist(u)+1 && hk_dfs(u2))
                pairU(u) = v;
                pairV(v) = u;
                found = true;
                return
            end
        end
        dist(u) = INF;
    end
end

