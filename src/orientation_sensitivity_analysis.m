clear;
clc;
close all;

%% =========================================================
% ORIENTATION SENSITIVITY ANALYSIS
% This analysis keeps the same undirected graph and the same
% failed-edge realization, while changing only edge orientation.
%% =========================================================

%% مكان حفظ النتائج
outDir = '/Users/bader_8778/Documents/MATLAB/Orientation_Sensitivity';

if ~exist(outDir, 'dir')
    mkdir(outDir);
end

detailsFile = fullfile(outDir, ...
    'Orientation_Sensitivity_Details.xlsx');

summaryFile = fullfile(outDir, ...
    'Orientation_Sensitivity_Summary.xlsx');

%% =========================================================
% اختبار أولي صغير
%% =========================================================

n_vals = [50 100 200 500 1000];
p_vals = [0.1 0.3 0.5 0.7];
q_vals = [0.1 0.3 0.5 0.7 0.9 1];

numGraphs = 5;
numOrientations = 20;

force_connected = true;

%% بذرة ثابتة لإمكانية إعادة التجربة
rng(2026, 'twister');

allDetails = table();

experimentNumber = 0;

%% =========================================================
% MAIN LOOPS
%% =========================================================

for ni = 1:length(n_vals)

    n = n_vals(ni);

    for pi = 1:length(p_vals)

        p = p_vals(pi);

        for graphID = 1:numGraphs

            fprintf('\nGenerating graph: n=%d, p=%.2f, graph=%d\n', ...
                n, p, graphID);

            %% إنشاء شبكة ER متصلة
            max_tries = 5000;
            ok = false;

            for t = 1:max_tries

                A = rand(n) < p;
                A = triu(A, 1);
                A = A + A.';

                G = graph(A);

                if ~force_connected || ...
                        numel(unique(conncomp(G))) == 1

                    ok = true;
                    break;
                end
            end

            if ~ok
                warning('Could not generate connected graph.');
                continue;
            end

            %% استخراج قائمة حواف الشبكة الأصلية
            [iu, ju] = find(triu(A, 1));
            m = numel(iu);

            for qi = 1:length(q_vals)

                q = q_vals(qi);

                experimentNumber = experimentNumber + 1;

                fprintf(['Experiment %d: n=%d, p=%.2f, ', ...
                    'q=%.2f, graph=%d\n'], ...
                    experimentNumber, n, p, q, graphID);

                %% =================================================
                % إنشاء عينة فشل واحدة فقط
                % الحافة تبقى باحتمال q
                %% =================================================

                keepEdge = rand(m, 1) < q;

                Afail = sparse(n, n);

                Afail(sub2ind([n n], ...
                    iu(keepEdge), ju(keepEdge))) = 1;

                Afail = Afail + Afail.';
                Afail = spones(Afail);

                edgesBefore = m;
                edgesAfter = nnz(triu(Afail, 1));

                actualFailureRatio = ...
                    (edgesBefore - edgesAfter) / edgesBefore;

                %% مصفوفات حفظ نتائج الاتجاهات
                driversBefore = zeros(numOrientations, 1);
                driversAfter = zeros(numOrientations, 1);

                driverRatioBefore = zeros(numOrientations, 1);
                driverRatioAfter = zeros(numOrientations, 1);

                driverDegradation = zeros(numOrientations, 1);

                %% =================================================
                % تغيير الاتجاه فقط
                %% =================================================

                for orientationID = 1:numOrientations

                    %% توجيه عشوائي مستقل للحواف الأصلية
                    flip = rand(m, 1) < 0.5;

                    Adir0 = sparse(n, n);

                    Adir0(sub2ind([n n], ...
                        iu(flip), ju(flip))) = 1;

                    Adir0(sub2ind([n n], ...
                        ju(~flip), iu(~flip))) = 1;

                    Adir0 = spones(Adir0);

                    %% SC قبل الفشل
                    [drv0, drv0Ratio] = ...
                        sc_driver_nodes_hk(Adir0);

                    %% الاحتفاظ باتجاه الحواف التي نجت فقط
                    idx1 = keepEdge & flip;
                    idx2 = keepEdge & ~flip;

                    AdirFail = sparse(n, n);

                    AdirFail(sub2ind([n n], ...
                        iu(idx1), ju(idx1))) = 1;

                    AdirFail(sub2ind([n n], ...
                        ju(idx2), iu(idx2))) = 1;

                    AdirFail = spones(AdirFail);

                    %% SC بعد الفشل
                    [drvAfter, drvAfterRatio] = ...
                        sc_driver_nodes_hk(AdirFail);

                    %% حفظ النتائج
                    driversBefore(orientationID) = ...
                        numel(drv0);

                    driversAfter(orientationID) = ...
                        numel(drvAfter);

                    driverRatioBefore(orientationID) = ...
                        drv0Ratio;

                    driverRatioAfter(orientationID) = ...
                        drvAfterRatio;

                    driverDegradation(orientationID) = ...
                        (numel(drvAfter) - numel(drv0)) / n;

                    %% صف تفصيلي لكل orientation
                    oneRow = table( ...
                        n, p, q, graphID, orientationID, ...
                        edgesBefore, edgesAfter, ...
                        actualFailureRatio, ...
                        driversBefore(orientationID), ...
                        driversAfter(orientationID), ...
                        driverRatioBefore(orientationID), ...
                        driverRatioAfter(orientationID), ...
                        driverDegradation(orientationID));

                    oneRow.Properties.VariableNames = { ...
                        'n', ...
                        'p', ...
                        'q', ...
                        'Graph_ID', ...
                        'Orientation_ID', ...
                        'Edges_Before', ...
                        'Edges_After', ...
                        'Actual_Failure_Ratio', ...
                        'Drivers_Before', ...
                        'Drivers_After', ...
                        'Driver_Ratio_Before', ...
                        'Driver_Ratio_After', ...
                        'Driver_Degradation'};

                    allDetails = [allDetails; oneRow]; %#ok<AGROW>

                    fprintf(['  Orientation %d/%d: ', ...
                        'before=%d, after=%d, degradation=%.4f\n'], ...
                        orientationID, numOrientations, ...
                        driversBefore(orientationID), ...
                        driversAfter(orientationID), ...
                        driverDegradation(orientationID));
                end
            end
        end
    end
end

%% =========================================================
% حفظ النتائج التفصيلية
%% =========================================================

writetable(allDetails, detailsFile);

fprintf('\nDetailed results saved to:\n%s\n', detailsFile);

%% =========================================================
% إنشاء جدول الملخص
%% =========================================================

groupVariables = {'n', 'p', 'q', 'Graph_ID'};

summaryTable = groupsummary( ...
    allDetails, ...
    groupVariables, ...
    {'mean', 'std', 'min', 'max'}, ...
    {'Drivers_Before', ...
     'Drivers_After', ...
     'Driver_Degradation'});

%% نسبة الاتجاهات التي زاد فيها عدد Drivers
positiveIncrease = groupsummary( ...
    allDetails, ...
    groupVariables, ...
    @(x) 100 * mean(x > 0), ...
    'Driver_Degradation');

positiveIncrease.Properties.VariableNames{end} = ...
    'Percent_Positive_Degradation';

summaryTable.Percent_Positive_Degradation = ...
    positiveIncrease.Percent_Positive_Degradation;

writetable(summaryTable, summaryFile);

fprintf('\nSummary results saved to:\n%s\n', summaryFile);

disp('Orientation sensitivity analysis completed.');