clear; clc; close all;

%% ===================== PATHS =====================
% Portable repository-relative paths
scriptDir = fileparts(mfilename('fullpath'));
repoDir   = fileparts(scriptDir);

dataDir     = fullfile(repoDir, 'data');
analysisDir = fullfile(repoDir, 'figures', 'analysis');

if ~exist(analysisDir,'dir'), mkdir(analysisDir); end

disp('Repository directory:')
disp(repoDir)

%% ===================== READ EXCEL =====================
excelFile = fullfile(dataDir, 'Network_results.xlsx');

if ~isfile(excelFile)
    error(['Network_results.xlsx not found: ' excelFile newline ...
           'Run main_robust_PDS_ER.m first to generate the results file.']);
end

T = readtable(excelFile);
n_vals = unique(T.n);
p_vals = unique(T.p);
q_vals = unique(T.q);

disp('Excel loaded successfully:')
disp(excelFile)

%% ===================== 3) ADD DERIVED METRICS IF NEEDED =====================
if ~ismember('PDS_Ratio_After', T.Properties.VariableNames)
    T.PDS_Ratio_After = T.PDS_After ./ T.n;
end

if ~ismember('Driver_Ratio_After', T.Properties.VariableNames)
    T.Driver_Ratio_After = T.Drivers_After ./ T.n;
end

if ~ismember('Matched_Ratio_After', T.Properties.VariableNames)
    T.Matched_Ratio_After = T.Matched_After ./ T.n;
end

if ~ismember('Observed_Fraction_After', T.Properties.VariableNames)
    denom = T.n - T.PDS_Before;
    denom(denom == 0) = NaN;
    T.Observed_Fraction_After = T.Controlled_After_OldPDS ./ denom;
end

%% إذا كانت أعمدة التدهور مخزنة كنسب 0-100 وحبيت ترسمها كنسبة مئوية مباشرة
% اتركها كما هي إذا هذا مطلوب
% وإذا كانت مخزنة 0-1 فاضربها في 100 هنا
% مثال:
% T.Driver_Degradation_Percent = 100 * T.Driver_Degradation_Percent;

%% ===================== 4) UNIQUE VALUES =====================
n_vals = unique(T.n);
p_vals = unique(T.p);

%% =========================================================
%% FIGURE A: Driver Ratio After
%% =========================================================
figA = figure('Name','Driver Ratio After','NumberTitle','off');
tiledlayout(2,2,'TileSpacing','compact','Padding','compact');

for pp = 1:length(p_vals)
    p0 = p_vals(pp);
    nexttile;
    hold on; grid on;

    for i = 1:length(n_vals)
        n0 = n_vals(i);

        rows = (T.n == n0) & (abs(T.p - p0) < 1e-12);
        Ts = T(rows,:);

        if isempty(Ts), continue; end
        Ts = sortrows(Ts, 'q');

        plot(Ts.q, Ts.Driver_Ratio_After, '-o', ...
            'LineWidth', 1.5, ...
            'MarkerSize', 6, ...
            'DisplayName', ['n=' num2str(n0)]);
    end

    xlabel('q');
    ylabel('Driver Ratio');
    title(['p = ' num2str(p0)]);
    xlim([0 1]);
    ylim([0 1]);
    hold off;
end

legend('Location','bestoutside');
sgtitle('Driver Ratio After');

exportgraphics(figA, ...
    fullfile(analysisDir,'Figure_A1_Driver_Ratio.pdf'), ...
    'ContentType','vector');

%% =========================================================
%% FIGURE B: PDS Ratio After
%% =========================================================
figB = figure('Name','PDS Ratio After','NumberTitle','off');
tiledlayout(2,2,'TileSpacing','compact','Padding','compact');

for pp = 1:length(p_vals)
    p0 = p_vals(pp);
    nexttile;
    hold on; grid on;

    for i = 1:length(n_vals)
        n0 = n_vals(i);

        rows = (T.n == n0) & (abs(T.p - p0) < 1e-12);
        Ts = T(rows,:);

        if isempty(Ts), continue; end
        Ts = sortrows(Ts, 'q');

        plot(Ts.q, Ts.PDS_Ratio_After, '-s', ...
            'LineWidth', 1.5, ...
            'MarkerSize', 6, ...
            'DisplayName', ['n=' num2str(n0)]);
    end

    xlabel('q');
    ylabel('PDS Ratio');
    title(['p = ' num2str(p0)]);
    xlim([0 1]);
    ylim([0 1]);
    hold off;
end

legend('Location','bestoutside');
sgtitle('PDS Ratio After');

exportgraphics(figB, ...
    fullfile(analysisDir,'Figure_A2_PDS_Ratio.pdf'), ...
    'ContentType','vector');

%% =========================================================
%% FIGURE B1: Driver Degradation
%% =========================================================
figB1 = figure('Name','Driver Degradation','NumberTitle','off');
tiledlayout(2,2,'TileSpacing','compact','Padding','compact');

for pp = 1:length(p_vals)
    p0 = p_vals(pp);
    nexttile;
    hold on; grid on;

    for i = 1:length(n_vals)
        n0 = n_vals(i);

        rows = (T.n == n0) & (abs(T.p - p0) < 1e-12);
        Ts = T(rows,:);

        if isempty(Ts), continue; end
        Ts = sortrows(Ts, 'q');

        plot(Ts.q, Ts.Driver_Degradation_Ratio, '-o', ...
            'LineWidth', 1.5, ...
            'MarkerSize', 6, ...
            'MarkerIndices', 1:2:length(Ts.q), ...
            'DisplayName', ['n=' num2str(n0)]);
    end

    xlabel('q');
    ylabel('Driver Degradation Ratio');
    title(['p = ' num2str(p0)]);
    xlim([0 1]);
    hold off;
end

legend('Location','bestoutside');
sgtitle('Driver Degradation');

exportgraphics(figB1, ...
    fullfile(analysisDir,'Figure_B1_Driver_Degradation.pdf'), ...
    'ContentType','vector');


%% =========================================================
%% FIGURE B2: PDS Degradation
%% =========================================================
figB2 = figure('Name','PDS Degradation','NumberTitle','off');
tiledlayout(2,2,'TileSpacing','compact','Padding','compact');

for pp = 1:length(p_vals)
    p0 = p_vals(pp);
    nexttile;
    hold on; grid on;

    for i = 1:length(n_vals)
        n0 = n_vals(i);

        rows = (T.n == n0) & (abs(T.p - p0) < 1e-12);
        Ts = T(rows,:);

        if isempty(Ts), continue; end
        Ts = sortrows(Ts, 'q');

        plot(Ts.q, Ts.PDS_Degradation_Ratio, '-s', ...
            'LineWidth', 1.5, ...
            'MarkerSize', 6, ...
            'MarkerIndices', 1:2:length(Ts.q), ...
            'DisplayName', ['n=' num2str(n0)]);
    end

    xlabel('q');
    ylabel('PDS Degradation Ratio');
    title(['p = ' num2str(p0)]);
    xlim([0 1]);
    hold off;
end

legend('Location','bestoutside');
sgtitle('PDS Degradation');

exportgraphics(figB2, ...
    fullfile(analysisDir,'Figure_B2_PDS_Degradation.pdf'), ...
    'ContentType','vector');

%% =========================================================
%% =========================================================
%% FIGURE C1: Matched Ratio After
%% =========================================================
%figC1 = figure('Name','Matched Ratio After','NumberTitle','off');
%tiledlayout(2,2,'TileSpacing','compact','Padding','compact');

%for pp = 1:length(p_vals)
  %  p0 = p_vals(pp);
   % nexttile;
    %hold on; grid on;

    %for i = 1:length(n_vals)
      %  n0 = n_vals(i);

        %rows = (T.n == n0) & (abs(T.p - p0) < 1e-12);
       % Ts = T(rows,:);

        %if isempty(Ts), continue; end
       % Ts = sortrows(Ts, 'q');

        %plot(Ts.q, Ts.Matched_Ratio_After, '-o', ...
          %  'LineWidth', 1.5, ...
            %'MarkerSize', 6, ...
            %'MarkerIndices', 1:2:length(Ts.q), ...
            %'DisplayName', ['n=' num2str(n0)]);
   % end

    %xlabel('q');
    %ylabel('Matched Ratio');
    %title(['p = ' num2str(p0)]);
    %xlim([0 1]);
    %ylim([0 1.05]);
    %hold off;
%end

%legend('Location','bestoutside');
%sgtitle('Matched Ratio After');

%exportgraphics(figC1, ...
   % fullfile(analysisDir,'Figure_C1_Matched_Ratio.pdf'), ...
    %'ContentType','vector');


%% =========================================================
%% FIGURE C2: Observed Fraction After
%% =========================================================
%figC2 = figure('Name','Observed Fraction After','NumberTitle','off');
%tiledlayout(2,2,'TileSpacing','compact','Padding','compact');

%for pp = 1:length(p_vals)
%    p0 = p_vals(pp);
 %   nexttile;
 %   hold on; grid on;

 %   for i = 1:length(n_vals)
  %      n0 = n_vals(i);

  %      rows = (T.n == n0) & (abs(T.p - p0) < 1e-12);
   %     Ts = T(rows,:);

  %      if isempty(Ts), continue; end
  %      Ts = sortrows(Ts, 'q');

 %       plot(Ts.q, Ts.Observed_Fraction_After, '-s', ...
   %         'LineWidth', 1.5, ...
  %          'MarkerSize', 6, ...
  %          'MarkerIndices', 1:2:length(Ts.q), ...
 %           'DisplayName', ['n=' num2str(n0)]);
%    end

%    xlabel('q');
%    ylabel('Observed Fraction');
%    title(['p = ' num2str(p0)]);
%    xlim([0 1]);
%    ylim([0 1.05]);
%    hold off;
%end

%legend('Location','bestoutside');
%sgtitle('Observed Fraction After');

%exportgraphics(figC2, ...
   % fullfile(analysisDir,'Figure_C2_Observed_Fraction.pdf'), ...
    %'ContentType','vector');
%% =========================================================
%% FIGURE D1: Control Degradation
%% =========================================================
figD1 = figure('Name','Control Degradation','NumberTitle','off');
tiledlayout(2,2,'TileSpacing','compact','Padding','compact');

for pp = 1:length(p_vals)
    p0 = p_vals(pp);
    nexttile;
    hold on; grid on;

    for i = 1:length(n_vals)
        n0 = n_vals(i);

        rows = (T.n == n0) & (abs(T.p - p0) < 1e-12);
        Ts = T(rows,:);

        if isempty(Ts), continue; end
        Ts = sortrows(Ts, 'q');

        plot(Ts.q, Ts.Control_Degradation_Ratio, '-o', ...
            'LineWidth', 1.5, ...
            'MarkerSize', 6, ...
            'MarkerIndices', 1:2:length(Ts.q), ...
            'DisplayName', ['n=' num2str(n0)]);
    end

    xlabel('q');
    ylabel('Control Degradation Ratio');
    title(['p = ' num2str(p0)]);
    xlim([0 1]);
    hold off;
end

legend('Location','bestoutside');
sgtitle('Control Degradation');

exportgraphics(figD1, ...
    fullfile(analysisDir,'Figure_C1_Control_Degradation.pdf'), ...
    'ContentType','vector');


%% =========================================================
%% FIGURE D2: Matching Degradation
%% =========================================================
figD2 = figure('Name','Matching Degradation','NumberTitle','off');
tiledlayout(2,2,'TileSpacing','compact','Padding','compact');

for pp = 1:length(p_vals)
    p0 = p_vals(pp);
    nexttile;
    hold on; grid on;

    for i = 1:length(n_vals)
        n0 = n_vals(i);

        rows = (T.n == n0) & (abs(T.p - p0) < 1e-12);
        Ts = T(rows,:);

        if isempty(Ts), continue; end
        Ts = sortrows(Ts, 'q');

        plot(Ts.q, Ts.Matching_Degradation_Ratio, '-s', ...
            'LineWidth', 1.5, ...
            'MarkerSize', 6, ...
            'MarkerIndices', 1:2:length(Ts.q), ...
            'DisplayName', ['n=' num2str(n0)]);
    end

    xlabel('q');
    ylabel('Matching Degradation Ratio');
    title(['p = ' num2str(p0)]);
    xlim([0 1]);
    hold off;
end

legend('Location','bestoutside');
sgtitle('Matching Degradation');

exportgraphics(figD2, ...
    fullfile(analysisDir,'Figure_C2_Matching_Degradation.pdf'), ...
    'ContentType','vector');
%% FIGURE F1: Driver Degradation vs Network Size
%% =========================================================
%% =========================================================
%% FIGURE F1: Driver Degradation vs Network Size (Grouped Bar)
%% =========================================================
figF1 = figure('Name','Driver Degradation vs Network Size','NumberTitle','off');
figF1.Position = [100 100 550 420];

t = tiledlayout(length(p_vals),1,'TileSpacing','compact','Padding','compact');

% ===== احسب ylim موحد لكل الرسومات =====
allY = [];
for pp = 1:length(p_vals)
    p0 = p_vals(pp);

    for qq = 1:length(q_vals)
        q0 = q_vals(qq);

        rows = (abs(T.p - p0) < 1e-12) & (abs(T.q - q0) < 1e-12);
        Ts = T(rows,:);

        if isempty(Ts), continue; end
        Ts = sortrows(Ts,'n');
        allY = [allY; Ts.Driver_Degradation_Ratio]; %#ok<AGROW>
    end
end

if isempty(allY)
    yMin = 0;
    yMax = 1;
else
    yMin = min(allY);
    yMax = max(allY);
    pad = 0.05 * max(1e-6, yMax - yMin);
    yMin = min(0, yMin - pad);
    yMax = yMax + pad;
end

legendHandles = [];
legendLabels  = strings(1,length(q_vals));

for pp = 1:length(p_vals)

    p0 = p_vals(pp);
    ax = nexttile;
    hold(ax,'on'); grid(ax,'on'); box(ax,'on');

    n_unique = unique(T.n);
    dataMat = nan(length(n_unique), length(q_vals));

    for qq = 1:length(q_vals)

        q0 = q_vals(qq);

        rows = (abs(T.p - p0) < 1e-12) & (abs(T.q - q0) < 1e-12);
        Ts = T(rows,:);

        if isempty(Ts), continue; end
        Ts = sortrows(Ts,'n');

        for ii = 1:length(n_unique)
            n0 = n_unique(ii);
            idx = Ts.n == n0;

            if any(idx)
                dataMat(ii,qq) = Ts.Driver_Degradation_Ratio(find(idx,1));
            end
        end
    end

    b = bar(ax, dataMat, 'grouped');

    for k = 1:length(b)
        b(k).BarWidth = 0.5;
        if pp == 1
            legendHandles = [legendHandles, b(k)]; %#ok<AGROW>
            legendLabels(k) = "q=" + string(q_vals(k));
        end
    end

    set(ax,'XTick',1:length(n_unique));
    set(ax,'XTickLabel',string(n_unique));

    xlabel(ax,'Network Size (n)');
    ylabel(ax,'Driver Deg. Ratio','FontSize',9);
    title(ax,['p = ' num2str(p0)]);

    ylim(ax,[yMin yMax]);

    hold(ax,'off');
end

lgd = legend(legendHandles, legendLabels, 'Location','eastoutside');
title(lgd,'q values');

sgtitle(t,'Driver Degradation vs Network Size');

exportgraphics(figF1, ...
    fullfile(analysisDir,'Figure_F1_Driver_Degradation_vs_NetworkSize.pdf'), ...
    'ContentType','vector');
%% =========================================================
%% FIGURE F2: PDS Degradation vs Network Size (Grouped Bar)
%% =========================================================
figF2 = figure('Name','PDS Degradation vs Network Size','NumberTitle','off');
figF2.Position = [100 100 550 420];

t = tiledlayout(length(p_vals),1,'TileSpacing','compact','Padding','compact');

% ===== احسب ylim موحد لكل الرسومات =====
allY = [];
for pp = 1:length(p_vals)
    p0 = p_vals(pp);

    for qq = 1:length(q_vals)
        q0 = q_vals(qq);

        rows = (abs(T.p - p0) < 1e-12) & (abs(T.q - q0) < 1e-12);
        Ts = T(rows,:);

        if isempty(Ts), continue; end
        Ts = sortrows(Ts,'n');
        allY = [allY; Ts.PDS_Degradation_Ratio]; %#ok<AGROW>
    end
end

if isempty(allY)
    yMin = 0;
    yMax = 1;
else
    yMin = min(allY);
    yMax = max(allY);
    pad = 0.05 * max(1e-6, yMax - yMin);
    yMin = min(0, yMin - pad);
    yMax = yMax + pad;
end

legendHandles = [];
legendLabels  = strings(1,length(q_vals));

for pp = 1:length(p_vals)

    p0 = p_vals(pp);
    ax = nexttile;
    hold(ax,'on'); grid(ax,'on'); box(ax,'on');

    n_unique = unique(T.n);
    dataMat = nan(length(n_unique), length(q_vals));

    for qq = 1:length(q_vals)

        q0 = q_vals(qq);

        rows = (abs(T.p - p0) < 1e-12) & (abs(T.q - q0) < 1e-12);
        Ts = T(rows,:);

        if isempty(Ts), continue; end
        Ts = sortrows(Ts,'n');

        for ii = 1:length(n_unique)
            n0 = n_unique(ii);
            idx = Ts.n == n0;

            if any(idx)
                dataMat(ii,qq) = Ts.PDS_Degradation_Ratio(find(idx,1));
            end
        end
    end

    b = bar(ax, dataMat, 'grouped');

    for k = 1:length(b)
        b(k).BarWidth = 0.5;   % أنحف من السابق
        if pp == 1
            legendHandles = [legendHandles, b(k)]; %#ok<AGROW>
            legendLabels(k) = "q=" + string(q_vals(k));
        end
    end

    set(ax,'XTick',1:length(n_unique));
    set(ax,'XTickLabel',string(n_unique));

    xlabel(ax,'Network Size (n)');
    ylabel(ax,'PDS Deg. Ratio','FontSize',9);

    % صياغة p بشكل صحيح
    title(ax,['p = ' num2str(p0)]);

    ylim(ax,[yMin yMax]);

    hold(ax,'off');
end

% Legend واحد فقط للشكل كله
lgd = legend(legendHandles, legendLabels, 'Location','eastoutside');
title(lgd,'q values');

sgtitle(t,'PDS Degradation vs Network Size');

exportgraphics(figF2, ...
    fullfile(analysisDir,'Figure_F2_PDS_Degradation_vs_NetworkSize.pdf'), ...
    'ContentType','vector');

%% ===================== FIGURE D1: Driver Nodes Before =====================

figD1 = figure('Name','Driver Nodes Before Failure','NumberTitle','off');
tiledlayout(2,2,'TileSpacing','compact','Padding','compact');

n_unique = unique(T.n);
p_unique = unique(T.p);

for pp = 1:length(p_unique)

    p0 = p_unique(pp);
    nexttile;
    hold on; grid on;

    for ii = 1:length(n_unique)

        n0 = n_unique(ii);

        rows = (T.n == n0) & (abs(T.p - p0) < 1e-12);
        Ts = T(rows,:);

        if isempty(Ts), continue; end
        Ts = sortrows(Ts,'q');

        plot(Ts.q, Ts.Drivers_Before, '-o', ...
            'LineWidth',1.5, ...
            'MarkerSize',6, ...
            'DisplayName',['n=' num2str(n0)]);
    end

    xlabel('q');
    ylabel('Driver Nodes');
    title(['p = ' num2str(p0)]);
    xlim([0 1]);
    hold off;

end

legend('Location','bestoutside');
sgtitle('Driver Nodes Before Failure');

exportgraphics(figD1, ...
    fullfile(analysisDir,'Figure_D1_Drivers_Before.pdf'), ...
    'ContentType','vector');

%% ===================== FIGURE D2: PDS Size Before =====================

figD2 = figure('Name','PDS Size Before Failure','NumberTitle','off');
tiledlayout(2,2,'TileSpacing','compact','Padding','compact');

for pp = 1:length(p_unique)

    p0 = p_unique(pp);
    nexttile;
    hold on; grid on;

    for ii = 1:length(n_unique)

        n0 = n_unique(ii);

        rows = (T.n == n0) & (abs(T.p - p0) < 1e-12);
        Ts = T(rows,:);

        if isempty(Ts), continue; end
        Ts = sortrows(Ts,'q');

        plot(Ts.q, Ts.PDS_Before, '--s', ...
            'LineWidth',1.5, ...
            'MarkerSize',6, ...
            'DisplayName',['n=' num2str(n0)]);
    end

    xlabel('q');
    ylabel('PDS Size');
    title(['p = ' num2str(p0)]);
    xlim([0 1]);
    hold off;

end

legend('Location','bestoutside');
sgtitle('PDS Size Before Failure');

exportgraphics(figD2, ...
    fullfile(analysisDir,'Figure_D2_PDS_Before.pdf'), ...
    'ContentType','vector');

%% ===== Figure E1: Edge Failure vs Driver Degradation =====

figE1 = figure('Name','Edge Failure vs Driver Degradation','NumberTitle','off');
figE1.Position = [100 100 650 420];

scatter(T.Edge_Failure_Ratio, T.Driver_Degradation_Ratio, 35,'r','filled')

xlabel('Edge Failure Ratio')
ylabel('Driver Degradation Ratio')

grid on
title('Impact of Edge Failures on Network Controllability')

exportgraphics(figE1, ...
    fullfile(analysisDir,'Figure_E1_EdgeFailure_vs_DriverDegradation.pdf'), ...
    'ContentType','vector');
%% ===== Figure E2: Edge Failure vs PDS Degradation =====

figE2 = figure('Name','Edge Failure vs PDS Degradation','NumberTitle','off');
figE2.Position = [120 120 650 420];

scatter(T.Edge_Failure_Ratio, T.PDS_Degradation_Ratio, 35,'b','filled')

xlabel('Edge Failure Ratio')
ylabel('PDS Degradation Ratio')

grid on
title('Impact of Edge Failures on Network Monitoring')

exportgraphics(figE2, ...
    fullfile(analysisDir,'Figure_E2_EdgeFailure_vs_PDSDegradation.pdf'), ...
    'ContentType','vector');

disp(['Analysis figures saved successfully to: ', analysisDir]);
