profile on
clear; clc; close all;

set(groot,'DefaultFigureVisible','on');
set(groot,'DefaultFigureWindowStyle','normal');
drawnow;

%% ===================== SAVE PATHS =====================
% Portable repository-relative paths
scriptDir = fileparts(mfilename('fullpath'));
repoDir   = fileparts(scriptDir);

dataDir = fullfile(repoDir, 'data');
figDir  = fullfile(repoDir, 'figures');

if ~exist(dataDir,'dir'), mkdir(dataDir); end
if ~exist(figDir,'dir'), mkdir(figDir); end

disp('Repository directory:')
disp(repoDir)

%% ===================== PARAMETER SETS =====================
n_vals = [50 100 200 500 1000 ];
p_vals = [0.1 0.3 0.5 0.7];
q_vals = [0.1 0.3 0.5 0.7 0.9 1];
MC = 200;
force_connected = true;

%% ===================== EXCEL FILE =====================
excelFile = fullfile(dataDir, 'Network_results.xlsx');
allResults = table();

%% ===================== MAIN LOOPS =====================
for ni = 1:length(n_vals)
    n = n_vals(ni);

    for pi = 1:length(p_vals)
        p = p_vals(pi);

        for qi = 1:length(q_vals)
            q = q_vals(qi);

            clc;
            disp('======================================================')
            disp(['Running experiment: n = ', num2str(n), ...
                  ', p = ', num2str(p), ...
                  ', q = ', num2str(q), ...
                  ', MC = ', num2str(MC)])
            disp('======================================================')

            % لتسمية الملفات
        pStr = sprintf('%.2f', p);
        qStr = sprintf('%.2f', q);
            tag  = sprintf('n%d_p%s_q%s', n, pStr, qStr);
            % ===================== CREATE SUBFOLDERS =====================
nDir = fullfile(figDir, ['n' num2str(n)]);
pDir = fullfile(nDir, ['p' pStr]);
qDir = fullfile(pDir, ['q' qStr]);

if ~exist(nDir,'dir'), mkdir(nDir); end
if ~exist(pDir,'dir'), mkdir(pDir); end
if ~exist(qDir,'dir'), mkdir(qDir); end

            %% ===================== Generate ER Undirected G(n,p) =====================
            max_tries = 5000;
            ok = false;

            if ~force_connected
                A = rand(n) < p;
                A = triu(A,1);
                A = A + A.';
                ok = true;
            else
                for t = 1:max_tries
                    A = rand(n) < p;
                    A = triu(A,1);
                    A = A + A.';
                    Gtry = graph(A);
                    if numel(unique(conncomp(Gtry))) == 1
                        ok = true;
                        break
                    end
                end
            end

            if ~ok
                warning(['Could not generate a connected G(n,p) for n=', num2str(n), ...
                         ', p=', num2str(p), '. Skipping...']);
                continue;
            end

            G = graph(A);

            %% ===================== FIGURE 1: Original =====================
            fig1 = figure(1); clf(fig1);
            set(fig1,'Name','Figure 1: Original','NumberTitle','off','Visible','on');

            h1 = plot(G,'layout','force');
            h1.MarkerSize = 4;
            h1.NodeLabel = {};
            title('Figure 1: Original ER Undirected Graph G(n,p)');
            drawnow;

            %% ===================== PDS (Academic): Greedy Closure + Pruning =====================
            S = greedy_pds_closure(A);
            S = prune_pds(A, S);
            S = unique(S(:));
            S = S(S>=1 & S<=n);

            %% -------- Original statistics --------
            numEdgesOriginal = numedges(G);

            observedOriginal = power_observed_from_S(A, S);
            numControlledOriginal = nnz(observedOriginal) - numel(S);

            disp('---- Original Graph ----')
            disp(['Edges (before failure) = ', num2str(numEdgesOriginal)])
            disp(['PDS size = ', num2str(numel(S))])
            disp(['Controlled nodes (before failure) = ', ...
                  num2str(numControlledOriginal), ...
                  ' / ', ...
                  num2str(n - numel(S))])

            num_e = nnz(triu(A,1));
            deg = degree(G);
            isolated = find(deg==0);

            disp(['Number of edges = ', num2str(num_e)])
            disp(['Number of isolated nodes = ', num2str(numel(isolated))])

            observed0 = power_observed_from_S(A, S);
            if ~all(observed0)
                warning('PDS did not observe all nodes on original graph (unexpected).');
            end

            disp('--- PDS (Closure-based) ---')
            disp(['PDS size = ', num2str(numel(S))])
            disp(['PDS nodes = ', mat2str(S(:).')])

            %% ===================== FIGURE 2: Original + PDS =====================
            fig2 = figure(2); clf(fig2);
            set(fig2,'Name','Figure 2: Original + PDS','NumberTitle','off','Visible','on');

            h2 = plot(G,'layout','force');
            h2.MarkerSize = 4;
            h2.NodeLabel = {};
            title(['Figure 2: Original Graph + PDS nodes | PDS size = ', num2str(numel(S))]);

            if ~isempty(S)
                highlight(h2, S, 'NodeColor','g');
            end
            drawnow;

            %% ===================== Robust Evaluation under Edge Failures =====================
            [iu,ju] = find(triu(A,1));
            m = numel(iu);

            [expCov, expDriver] = estimate_expected_coverage(n, iu, ju, m, S, q, MC);
            disp('--- Robust evaluation (edge survival q) ---')
            disp(['q = ', num2str(q), ', MC = ', num2str(MC)])
            disp(['Expected observed nodes = ', num2str(expCov), ' out of ', num2str(n)])
            disp(['Expected observed fraction = ', num2str(expCov/n)])
            disp(['Expected driver ratio (SC) = ', num2str(expDriver)])

            %% ===================== SC (before failure): FIXED orientation =====================
            flip = rand(m,1) < 0.5;

            Adir0 = sparse(n,n);
            Adir0(sub2ind([n n], iu(flip),  ju(flip)))  = 1;
            Adir0(sub2ind([n n], ju(~flip), iu(~flip))) = 1;
            Adir0 = spones(Adir0);

            [drv0, drv0_ratio] = sc_driver_nodes_hk(Adir0);
            matched0 = n - numel(drv0);

            disp('---- Structural Controllability (SC) ----')
            disp(['Driver ratio (before failure) = ', num2str(drv0_ratio)])
            disp(['#Drivers (before failure) = ', num2str(numel(drv0)), ' / ', num2str(n)])
            disp(['Drivers (before failure) = ', mat2str(drv0(:).')])
            disp(['Matched nodes (before failure) = ', num2str(matched0), ' / ', num2str(n)])

            %% ===================== FIGURE 6: SC BEFORE failure =====================
            fig6 = figure(6); clf(fig6);
            set(fig6,'Name','Figure 6: SC BEFORE failure','NumberTitle','off','Visible','on');

            h6 = plot(digraph(Adir0),'layout','force');
            h6.MarkerSize = 4;
            h6.ArrowSize = 3;
            h6.NodeLabel = {};
            title(['Figure 6: SC BEFORE failure | #Drivers = ', ...
                   num2str(numel(drv0)), ...
                   ' | Matched = ', ...
                   num2str(matched0), ...
                   ' / ', ...
                   num2str(n)]);

            if ~isempty(drv0)
                highlight(h6, drv0, 'NodeColor','g');
            end
            drawnow;

            %% ===================== Failure sample =====================
            Afail = sample_failed_adjacency(n, iu, ju, m, q);
            Gfail = graph(Afail);
            Gfail.Nodes.Name = string((1:n)');

            %% ===== PDS AFTER failure (recompute on Afail) =====
            S_fail = greedy_pds_closure(Afail);
            S_fail = prune_pds(Afail, S_fail);
            S_fail = unique(S_fail(:));
            S_fail = S_fail(S_fail>=1 & S_fail<=n);

            obsFail = power_observed_from_S(Afail, S_fail);
            numControlledFail = nnz(obsFail) - numel(S_fail);

            % Figure 3 only: old PDS on failed graph
            obsFail_oldS = power_observed_from_S(Afail, S);
            numControlledFail_oldS = nnz(obsFail_oldS) - numel(S);

            disp('--- PDS AFTER failure ---')
            disp(['PDS size(after) = ', num2str(numel(S_fail))])
            disp(['PDS nodes(after) = ', mat2str(S_fail(:).')])

            numEdgesFail = numedges(Gfail);

            %% ===================== SC (after failure sample): FIXED orientation =====================
            keepEdge = Afail(sub2ind([n n], iu, ju)) ~= 0;

            Adir_fail_fixed = sparse(n,n);
            idx1 = keepEdge & flip;
            idx2 = keepEdge & ~flip;

            Adir_fail_fixed(sub2ind([n n], iu(idx1), ju(idx1))) = 1;
            Adir_fail_fixed(sub2ind([n n], ju(idx2), iu(idx2))) = 1;
            Adir_fail_fixed = spones(Adir_fail_fixed);

            [drv_fixed, drv_fixed_ratio] = sc_driver_nodes_hk(Adir_fail_fixed);
            matched_after = n - numel(drv_fixed);

            disp('---- SC (after failure sample, FIXED orientation) ----')
            disp(['#Edges(Adir_fail_fixed) = ', num2str(nnz(Adir_fail_fixed))])
            disp(['#Drivers(after-fixed) = ', num2str(numel(drv_fixed)), ' / ', num2str(n)])
            disp(['Driver ratio(after-fixed) = ', num2str(drv_fixed_ratio)])
            disp(['Driver nodes(after-fixed) = ', mat2str(drv_fixed(:).')])
            disp(['Matched nodes(after-fixed) = ', num2str(matched_after), ' / ', num2str(n)])

            %% ===================== Percentage Degradation =====================
          %  driver_degradation   = (numel(drv_fixed) - numel(drv0)) / max(numel(drv0),1);
            driver_degradation   = (numel(drv_fixed) - numel(drv0)) / n;
            matching_degradation = (matched0 - matched_after) / max(matched0,1);
            %matching_degradation = (matched0 - matched_after) / n;
         %   pds_degradation      = (numel(S_fail) - numel(S)) / max(numel(S),1);
              pds_degradation      = (numel(S_fail) - numel(S)) / n;
            control_degradation  = (numControlledOriginal - numControlledFail) / max(numControlledOriginal,1);
            %control_degradation  = (numControlledOriginal - numControlledFail) / n;

            disp(' ')
            disp('---- Normalized Change by n ----')
            disp(['Driver degradation = ', num2str(driver_degradation)])
            disp(['Matching degradation = ', num2str(matching_degradation)])
            disp(['PDS degradation = ', num2str(pds_degradation)])
            disp(['Control degradation = ', num2str(control_degradation)])

            %% ===================== FIGURE 7: SC AFTER failure (OLD drivers only) =====================
            fig7 = figure(7); clf(fig7);
            set(fig7,'Name','Figure 7: SC AFTER failure (OLD drivers only)','NumberTitle','off','Visible','on');

            Dafter = digraph(Adir_fail_fixed);
            stillActive = intersect(drv0, drv_fixed);

            h7 = plot(Dafter,'layout','force');
            h7.MarkerSize = 4;
            h7.ArrowSize = 3;
            h7.NodeLabel = {};

            title(['Figure 7: SC AFTER failure | OLD drivers still active = ', ...
                   num2str(numel(stillActive)), ...
                   ' | Matched(after) = ', ...
                   num2str(matched_after), ...
                   ' / ', ...
                   num2str(n)]);

            if ~isempty(stillActive)
                highlight(h7, stillActive, 'NodeColor','r');
            end
            drawnow;

            %% ===================== FIGURE 8: SC AFTER failure (fixed orientation) =====================
            fig8 = figure(8); clf(fig8);
            set(fig8,'Name','Figure 8: SC AFTER failure','NumberTitle','off','Visible','on');

            h8 = plot(digraph(Adir_fail_fixed),'layout','force');
            h8.MarkerSize = 4;
            h8.ArrowSize = 4;
            h8.NodeLabel = {};

            title(['Figure 8: SC AFTER failure (fixed orientation) | #Drivers = ', ...
                   num2str(numel(drv_fixed)), ...
                   ' | Matched = ', ...
                   num2str(matched_after), ...
                   ' / ', ...
                   num2str(n)]);

            if ~isempty(drv_fixed)
                highlight(h8, drv_fixed, 'NodeColor','r');
            end
            drawnow;

            %% ===================== FIGURE 3: Failed-edge sample =====================
            fig3 = figure(3); clf(fig3);
            hf = plot(Gfail,'layout','force');
            hf.MarkerSize = 4;
          %  hf.NodeLabel = Gfail.Nodes.Name;
                hf.NodeLabel = {};
            title(['Figure 3: Failed-edge sample | Edges = ', ...
                   num2str(numEdgesFail), ...
                   ' | PDS size = ', ...
                   num2str(numel(S)), ...
                   ' | Controlled = ', ...
                   num2str(numControlledFail_oldS), ...
                   ' / ', ...
                   num2str(n - numel(S))]);

            highlight(hf, string(find(obsFail_oldS)), 'NodeColor','b');
            highlight(hf, string(S), 'NodeColor','r');
            drawnow;

            %% ===================== FIGURE 5: PDS groups + controlled nodes (AFTER failure) =====================
            fig5 = figure(5); clf(fig5);

            S0 = unique(S_fail(:));
            n0 = size(Afail,1);
            obs = obsFail(:);

            owner = zeros(n0,1);
            owner(S0) = S0;

            edgeGroup = repmat({zeros(0,2)}, numel(S0), 1);

            for k = 1:numel(S0)
                seed = S0(k);
                if ~obs(seed), continue; end

                nb = find(Afail(seed,:)~=0);
                nb = nb(obs(nb));

                for u = nb(:).'
                    if owner(u)==0
                        owner(u) = seed;
                    end
                    edgeGroup{k} = [edgeGroup{k}; seed, u]; %#ok<AGROW>
                end
            end

            observed2 = false(n,1);
            observed2(S0) = true;
            for k = 1:numel(S0)
                seed = S0(k);
                observed2(find(Afail(seed,:)~=0)) = true;
            end
            observed2 = observed2 & obs;

            changed = true;
            while changed
                changed = false;
                obs_nodes = find(observed2).';
                for v = obs_nodes
                    nb = find(Afail(v,:)~=0);
                    nb = nb(obs(nb));
                    unobs = nb(~observed2(nb));
                    if numel(unobs)==1
                        u = unobs(1);
                        if ~observed2(u)
                            observed2(u) = true;
                            changed = true;

                            if owner(v)==0
                                owner(v) = S0(1);
                            end
                            owner(u) = owner(v);

                            idx = find(S0==owner(v),1);
                            edgeGroup{idx} = [edgeGroup{idx}; v, u]; %#ok<AGROW>
                        end
                    end
                end
            end

            for i = find(obs).'
                if owner(i)==0
                    owner(i) = S0(1);
                end
            end

            Eall = zeros(0,2);
            for k = 1:numel(edgeGroup)
                if ~isempty(edgeGroup{k})
                    Eall = [Eall; edgeGroup{k}]; %#ok<AGROW>
                end
            end
            if ~isempty(Eall)
                Eall = unique(Eall,'rows','stable');
                sameOwner = owner(Eall(:,1)) == owner(Eall(:,2));
                Eall = Eall(sameOwner,:);
            end

            allNames = string((1:n0)');
            obsNames = string(find(obs));

            if isempty(Eall)
                Gc = graph([],[],[], allNames);
            else
                Gc = graph(string(Eall(:,1)), string(Eall(:,2)), [], allNames);
            end
            Gc = subgraph(Gc, obsNames);

            X = nan(n0,1);
            Y = nan(n0,1);

            numGroups = numel(S0);
            cols = max(1, ceil(sqrt(numGroups)));
            dx = 5;
            dy = 5;

            for k = 1:numGroups
                seed = S0(k);
                groupIdx = find(owner == seed & obs);
                groupIdx = unique([seed; groupIdx(:)]);
                groupIdx = groupIdx(obs(groupIdx));
                if isempty(groupIdx), continue; end

                groupNames = string(groupIdx);
                Gsub = subgraph(Gc, groupNames);

                ptmp = plot(Gsub,'layout','force','Visible','off');
                xg = ptmp.XData(:);
                yg = ptmp.YData(:);
                delete(ptmp);

                row = floor((k-1)/cols);
                col = mod((k-1), cols);
                xg = xg + col*dx;
                yg = yg - row*dy;

                idxGlobal = str2double(Gsub.Nodes.Name);
                X(idxGlobal) = xg;
                Y(idxGlobal) = yg;
            end

            keep = ~isnan(X) & ~isnan(Y) & obs;
            keepNames = string(find(keep));
            Gc_plot = subgraph(Gc, keepNames);

            if numnodes(Gc_plot) > 0
                idxPlot = str2double(Gc_plot.Nodes.Name);

                h5 = plot(Gc_plot, 'XData', X(idxPlot), 'YData', Y(idxPlot));
                set(gca,'XColor','k','YColor','k')
                set(gca,'XTick',[])
                set(gca,'YTick',[])
                box on
                title(['Figure 5: PDS groups (AFTER failure) | PDS size = ', ...
                       num2str(numel(S_fail)), ...
                       ' | Controlled = ', ...
                       num2str(numControlledFail), ...
                       ' / ', ...
                       num2str(n - numel(S_fail))]);

              %  h5.NodeLabel = Gc_plot.Nodes.Name;
                    h5.NodeLabel = {};
                    h5.MarkerSize = 4;
                seedsShown = intersect(string(S0), Gc_plot.Nodes.Name);
                if ~isempty(seedsShown)
                    highlight(h5, seedsShown, 'NodeColor','r');
                end

                controlledNames = setdiff(Gc_plot.Nodes.Name, string(S0));
                if ~isempty(controlledNames)
                    highlight(h5, controlledNames, 'NodeColor','b');
                end
            else
                title('Figure 5: No observed nodes after failure');
            end
            drawnow;

            %% ===================== FIGURE 4: PDS groups + controlled nodes (ORIGINAL) =====================
            fig4 = figure(4); clf(fig4);

            S0 = unique(S(:));
            owner = zeros(n,1);
            owner(S0) = S0;

            observed = false(n,1);
            edgeGroup = repmat({zeros(0,2)}, numel(S0), 1);

            observed(S0) = true;
            for k = 1:numel(S0)
                seed = S0(k);
                nb = find(A(seed,:)~=0);
                observed(nb) = true;

                for u = nb(:).'
                    if owner(u)==0
                        owner(u) = seed;
                    end
                    edgeGroup{k} = [edgeGroup{k}; seed, u]; %#ok<AGROW>
                end
            end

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

                            if owner(v)==0
                                owner(v) = S0(1);
                            end
                            owner(u) = owner(v);

                            idx = find(S0==owner(v),1);
                            edgeGroup{idx} = [edgeGroup{idx}; v, u]; %#ok<AGROW>
                        end
                    end
                end
            end

            Eall = zeros(0,2);
            for k = 1:numel(edgeGroup)
                if ~isempty(edgeGroup{k})
                    Eall = [Eall; edgeGroup{k}]; %#ok<AGROW>
                end
            end

            if ~isempty(Eall)
                Eall = unique(Eall,'rows','stable');
                sameOwner = owner(Eall(:,1)) == owner(Eall(:,2));
                Eall = Eall(sameOwner,:);
            end

            allNames = string((1:n)');
            if isempty(Eall)
                Gc = graph([],[],[],allNames);
            else
                Gc = graph(string(Eall(:,1)), string(Eall(:,2)), [], allNames);
            end

            X = nan(n,1);
            Y = nan(n,1);

            numGroups = numel(S0);
            cols = max(1, ceil(sqrt(numGroups)));
            dx = 8;
            dy = 8;

            for k = 1:numGroups
                seed = S0(k);
                groupIdx = find(owner == seed);
                groupIdx = unique([seed; groupIdx(:)]);
                groupNames = string(groupIdx);

                Gsub = subgraph(Gc, groupNames);

                ptmp = plot(Gsub,'layout','force','Visible','off');
                xg = ptmp.XData(:);
                yg = ptmp.YData(:);
                delete(ptmp);

                row = floor((k-1)/cols);
                col = mod((k-1), cols);
                xg = xg + col*dx;
                yg = yg - row*dy;

                idxGlobal = str2double(Gsub.Nodes.Name);
                X(idxGlobal) = xg;
                Y(idxGlobal) = yg;
            end

            keep = ~isnan(X) & ~isnan(Y);
            keepNames = string(find(keep));
            Gc_plot = subgraph(Gc, keepNames);

            idxPlot4 = str2double(Gc_plot.Nodes.Name);
            h4 = plot(Gc_plot, 'XData', X(idxPlot4), 'YData', Y(idxPlot4));
            set(gca,'XColor','k','YColor','k')
            set(gca,'XTick',[])
            set(gca,'YTick',[])
            box on
            title(['Figure 4: PDS groups + controlled nodes (on original graph) | PDS size = ', ...
                   num2str(numel(S)), ...
                   ' | Controlled = ', ...
                   num2str(numControlledOriginal), ...
                   ' / ', ...
                   num2str(n - numel(S))]);

          %  h4.NodeLabel = Gc_plot.Nodes.Name;
h4.NodeLabel = {};
h4.MarkerSize = 4;
            highlight(h4, string(S0), 'NodeColor','g');
            controlledNames = setdiff(keepNames, string(S0));
            if ~isempty(controlledNames)
                highlight(h4, controlledNames, 'NodeColor','b');
            end
            drawnow;

            %% ===================== SAVE RESULTS TO TABLE =====================
            numDrivers_before = numel(drv0);
            numDrivers_after  = numel(drv_fixed);

            matched_before = n - numDrivers_before;
            matched_after  = n - numDrivers_after;

            pds_before = numel(S);
            pds_after  = numel(S_fail);
Driver_Ratio_After = numDrivers_after / n;
PDS_Ratio_After    = pds_after / n;
            controlled_before = numControlledOriginal;
            % قبل إعادة حساب PDS (باستخدام S القديمة)
controlled_after_oldPDS = numControlledFail_oldS;

% بعد إعادة حساب PDS (باستخدام S_fail)
controlled_after_newPDS = numControlledFail;

            oneResult = table( ...
                n, p, q, MC, ...
                numEdgesOriginal, numEdgesFail, ...
                pds_before, pds_after, ...
                controlled_before, controlled_after_oldPDS, controlled_after_newPDS, ...
                numDrivers_before, numDrivers_after, ...
                matched_before, matched_after, ...
                Driver_Ratio_After, PDS_Ratio_After, ...
                driver_degradation, matching_degradation, ...
                pds_degradation, control_degradation);

            oneResult.Properties.VariableNames = { ...
                'n', 'p', 'q', 'MC', ...
                'Edges_Before', 'Edges_After', ...
               'PDS_Before', 'PDS_After', ...
'Controlled_Before', 'Controlled_After_OldPDS', 'Controlled_After_NewPDS', ...
                'Drivers_Before', 'Drivers_After', ...
                'Matched_Before', 'Matched_After', ...
                'Driver_Ratio_After', 'PDS_Ratio_After', ...
                'Driver_Degradation_Ratio', ...
                'Matching_Degradation_Ratio', ...
                'PDS_Degradation_Ratio', ...
                'Control_Degradation_Ratio'};
            % ===== مؤشرات المقارنة بين التحكم والمراقبة =====
oneResult.Driver_to_PDS_After = ...
    oneResult.Drivers_After ./ oneResult.PDS_After;

oneResult.Degradation_Difference = ...
    oneResult.Driver_Degradation_Ratio - oneResult.PDS_Degradation_Ratio;

oneResult.Edge_Failure_Ratio = ...
    (oneResult.Edges_Before - oneResult.Edges_After) ./ oneResult.Edges_Before;

            allResults = [allResults; oneResult]; %#ok<AGROW>

            %% ===================== SAVE FIGURES =====================
            disp('Saving figures...')

            try
       %         exportgraphics(fig1, fullfile(figDir, ['Figure1_OriginalGraph_' tag '.png']), 'Resolution',300);
          %      exportgraphics(fig2, fullfile(figDir, ['Figure2_PDS_' tag '.png']), 'Resolution',300);
            %    exportgraphics(fig3, fullfile(figDir, ['Figure3_FailedGraph_' tag '.png']), 'Resolution',300);
              %  exportgraphics(fig4, fullfile(figDir, ['Figure4_PDS_Groups_Original_' tag '.png']), 'Resolution',300);
               % exportgraphics(fig5, fullfile(figDir, ['Figure5_PDS_Groups_AfterFailure_' tag '.png']), 'Resolution',300);
               % exportgraphics(fig6, fullfile(figDir, ['Figure6_SC_BeforeFailure_' tag '.png']), 'Resolution',300);
               % exportgraphics(fig7, fullfile(figDir, ['Figure7_SC_OldDrivers_' tag '.png']), 'Resolution',300);
               % exportgraphics(fig8, fullfile(figDir, ['Figure8_SC_AfterFailure_' tag '.png']), 'Resolution',300);

exportgraphics(fig1, fullfile(qDir, 'Figure1_OriginalGraph.pdf'), 'ContentType','vector');
exportgraphics(fig2, fullfile(qDir, 'Figure2_PDS.pdf'), 'ContentType','vector');
exportgraphics(fig3, fullfile(qDir, 'Figure3_FailedGraph.pdf'), 'ContentType','vector');
exportgraphics(fig4, fullfile(qDir, 'Figure4_PDS_Groups_Original.pdf'), 'ContentType','vector');
exportgraphics(fig5, fullfile(qDir, 'Figure5_PDS_Groups_AfterFailure.pdf'), 'ContentType','vector');
exportgraphics(fig6, fullfile(qDir, 'Figure6_SC_BeforeFailure.pdf'), 'ContentType','vector');
exportgraphics(fig7, fullfile(qDir, 'Figure7_SC_OldDrivers.pdf'), 'ContentType','vector');
exportgraphics(fig8, fullfile(qDir, 'Figure8_SC_AfterFailure.pdf'), 'ContentType','vector');

                disp(['All figures saved successfully to: ', figDir])
            catch ME
                disp(['Some figures were not saved: ', ME.message])
            end
        end
    end
end

%% ===================== SAVE ALL RESULTS TO EXCEL =====================

writetable(allResults, excelFile);
disp(['All results saved successfully to: ', excelFile]);
