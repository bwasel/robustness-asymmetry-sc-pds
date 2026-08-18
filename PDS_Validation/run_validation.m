clear;
clc;
close all;

%% =========================================================
%  EXACT VALIDATION OF THE GREEDY-PRUNED PDS HEURISTIC
%
%  This script:
%  1. Generates small connected ER graphs.
%  2. Computes the original greedy-pruned PDS.
%  3. Computes the exact minimum PDS.
%  4. Applies random edge failures.
%  5. Repeats the comparison after failure.
%  6. Saves detailed and summary results.
%
%  The original simulation code is not modified.
%% =========================================================

rng(2026, 'twister');

%% =========================================================
%  PATHS
%% =========================================================

% Path of this validation folder.
validationFolder = fileparts(mfilename('fullpath'));

if isempty(validationFolder)
    validationFolder = pwd;
end

addpath(validationFolder);

% ----------------------------------------------------------
% IMPORTANT:
% Replace the following path with the folder containing
% the original MATLAB code and original PDS functions.
% ----------------------------------------------------------

originalCodeFolder = ...
    '/Users/bader_8778/Documents/MATLAB';

if ~isfolder(originalCodeFolder)
    error(['Original code folder was not found: ', ...
           originalCodeFolder]);
end

addpath(genpath(originalCodeFolder));

%% =========================================================
%  VERIFY ORIGINAL FUNCTIONS
%% =========================================================

requiredFunctions = {
    'greedy_pds_closure'
    'prune_pds'
    'power_observed_from_S'
    };

for functionIndex = 1:numel(requiredFunctions)

    functionName = requiredFunctions{functionIndex};

    if exist(functionName, 'file') == 0
        error(['MATLAB cannot find the original function: ', ...
               functionName, ...
               newline, ...
               'Confirm that its .m file is available in ', ...
               'originalCodeFolder.']);
    end
end

disp('Original PDS functions were found successfully.');

%% =========================================================
%  EXPERIMENT SETTINGS — INITIAL TEST
%% =========================================================

% Start with these small values.
nValues = [10, 12, 14];
pValues = [0.1, 0.3, 0.5, 0.7];
qValues = [0.1, 0.3, 0.5, 0.7, 0.9];
numberOfGraphs = 20;

%% =========================================================
%  OUTPUT SETTINGS
%% =========================================================

outputFolder = fullfile(validationFolder, ...
    'PDS_Validation_Results');

if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end

excelFile = fullfile(outputFolder, ...
    'PDS_Validation_Results.xlsx');

matFile = fullfile(outputFolder, ...
    'PDS_Validation_Results.mat');

%% =========================================================
%  RESULT STORAGE
%% =========================================================

results = struct([]);

caseID = 0;

totalCases = ...
    numel(nValues) * ...
    numel(pValues) * ...
    numberOfGraphs * ...
    numel(qValues);

fprintf('\n');
fprintf('=============================================\n');
fprintf('PDS EXACT VALIDATION\n');
fprintf('=============================================\n');
fprintf('Expected comparisons: %d\n', totalCases);
fprintf('n values: %s\n', mat2str(nValues));
fprintf('p values: %s\n', mat2str(pValues));
fprintf('q values: %s\n', mat2str(qValues));
fprintf('Graphs per configuration: %d\n', numberOfGraphs);
fprintf('=============================================\n\n');

overallTimer = tic;

%% =========================================================
%  MAIN EXPERIMENT
%% =========================================================

for nIndex = 1:numel(nValues)

    n = nValues(nIndex);

    for pIndex = 1:numel(pValues)

        p = pValues(pIndex);

        for graphIndex = 1:numberOfGraphs

            %% ---------------------------------------------
            % Generate one connected original graph
            %% ---------------------------------------------

            A = generate_connected_er_validation(n, p);

            A = spones(A);

            originalEdges = nnz(triu(A, 1));

            %% ---------------------------------------------
            % Greedy-pruned PDS before failure
            %% ---------------------------------------------

            greedyTimer = tic;

            S_greedy_before = greedy_pds_closure(A);
            S_greedy_before = prune_pds(A, S_greedy_before);
            S_greedy_before = unique(S_greedy_before(:));
            S_greedy_before = ...
                S_greedy_before( ...
                S_greedy_before >= 1 & ...
                S_greedy_before <= n);

            greedyTimeBefore = toc(greedyTimer);

            greedySizeBefore = numel(S_greedy_before);

            observedGreedyBefore = ...
                power_observed_from_S(A, S_greedy_before);

            if ~all(observedGreedyBefore(:))
                error(['Greedy solution before failure is ', ...
                       'not a valid PDS.']);
            end

            %% ---------------------------------------------
            % Exact minimum PDS before failure
            %% ---------------------------------------------

            exactTimer = tic;

            [S_exact_before, exactSizeBefore, testedBefore] = ...
                exact_minimum_pds_validation( ...
                A, greedySizeBefore);

            exactTimeBefore = toc(exactTimer);

            %% ---------------------------------------------
            % Apply each edge-survival probability
            %% ---------------------------------------------

            for qIndex = 1:numel(qValues)

                q = qValues(qIndex);

                Afail = ...
                    apply_random_failures_validation(A, q);

                survivingEdges = nnz(triu(Afail, 1));

                actualSurvivalRatio = ...
                    survivingEdges / max(originalEdges, 1);

                %% -----------------------------------------
                % Greedy-pruned PDS after failure
                %% -----------------------------------------

                greedyTimer = tic;

                S_greedy_after = ...
                    greedy_pds_closure(Afail);

                S_greedy_after = ...
                    prune_pds(Afail, S_greedy_after);

                S_greedy_after = ...
                    unique(S_greedy_after(:));

                S_greedy_after = ...
                    S_greedy_after( ...
                    S_greedy_after >= 1 & ...
                    S_greedy_after <= n);

                greedyTimeAfter = toc(greedyTimer);

                greedySizeAfter = numel(S_greedy_after);

                observedGreedyAfter = ...
                    power_observed_from_S( ...
                    Afail, S_greedy_after);

                if ~all(observedGreedyAfter(:))
                    error(['Greedy solution after failure is ', ...
                           'not a valid PDS.']);
                end

                %% -----------------------------------------
                % Exact minimum PDS after failure
                %% -----------------------------------------

                exactTimer = tic;

                [S_exact_after, exactSizeAfter, testedAfter] = ...
                    exact_minimum_pds_validation( ...
                    Afail, greedySizeAfter);

                exactTimeAfter = toc(exactTimer);

                %% -----------------------------------------
                % Validation metrics
                %% -----------------------------------------

                errorBefore = ...
                    greedySizeBefore - exactSizeBefore;

                errorAfter = ...
                    greedySizeAfter - exactSizeAfter;

                ratioBefore = ...
                    greedySizeBefore / exactSizeBefore;

                ratioAfter = ...
                    greedySizeAfter / exactSizeAfter;

                deltaGreedy = ...
                    (greedySizeAfter - greedySizeBefore) / n;

                deltaExact = ...
                    (exactSizeAfter - exactSizeBefore) / n;

                deltaDifference = ...
                    deltaGreedy - deltaExact;

                exactMatchBefore = ...
                    greedySizeBefore == exactSizeBefore;

                exactMatchAfter = ...
                    greedySizeAfter == exactSizeAfter;

                %% -----------------------------------------
                % Save one result
                %% -----------------------------------------

                caseID = caseID + 1;

                results(caseID).CaseID = caseID;

                results(caseID).n = n;
                results(caseID).p = p;
                results(caseID).q = q;
                results(caseID).GraphIndex = graphIndex;

                results(caseID).OriginalEdges = ...
                    originalEdges;

                results(caseID).SurvivingEdges = ...
                    survivingEdges;

                results(caseID).ActualSurvivalRatio = ...
                    actualSurvivalRatio;

                results(caseID).GreedyBefore = ...
                    greedySizeBefore;

                results(caseID).ExactBefore = ...
                    exactSizeBefore;

                results(caseID).ErrorBefore = ...
                    errorBefore;

                results(caseID).RatioBefore = ...
                    ratioBefore;

                results(caseID).ExactMatchBefore = ...
                    exactMatchBefore;

                results(caseID).GreedyAfter = ...
                    greedySizeAfter;

                results(caseID).ExactAfter = ...
                    exactSizeAfter;

                results(caseID).ErrorAfter = ...
                    errorAfter;

                results(caseID).RatioAfter = ...
                    ratioAfter;

                results(caseID).ExactMatchAfter = ...
                    exactMatchAfter;

                results(caseID).DeltaGreedy = ...
                    deltaGreedy;

                results(caseID).DeltaExact = ...
                    deltaExact;

                results(caseID).DeltaDifference = ...
                    deltaDifference;

                results(caseID).TestedSetsBefore = ...
                    testedBefore;

                results(caseID).TestedSetsAfter = ...
                    testedAfter;

                results(caseID).GreedyTimeBefore = ...
                    greedyTimeBefore;

                results(caseID).ExactTimeBefore = ...
                    exactTimeBefore;

                results(caseID).GreedyTimeAfter = ...
                    greedyTimeAfter;

                results(caseID).ExactTimeAfter = ...
                    exactTimeAfter;

                results(caseID).GreedySetBefore = ...
                    string(mat2str(S_greedy_before(:).'));

                results(caseID).ExactSetBefore = ...
                    string(mat2str(S_exact_before(:).'));

                results(caseID).GreedySetAfter = ...
                    string(mat2str(S_greedy_after(:).'));

                results(caseID).ExactSetAfter = ...
                    string(mat2str(S_exact_after(:).'));

                %% -----------------------------------------
                % Display progress
                %% -----------------------------------------

                fprintf( ...
                    ['Case %d/%d | n=%d p=%.1f q=%.1f | ', ...
                     'Before G/E=%d/%d | ', ...
                     'After G/E=%d/%d\n'], ...
                    caseID, totalCases, ...
                    n, p, q, ...
                    greedySizeBefore, exactSizeBefore, ...
                    greedySizeAfter, exactSizeAfter);
            end
        end
    end
end

totalExecutionTime = toc(overallTimer);

%% =========================================================
%  CONVERT TO TABLE
%% =========================================================

T = struct2table(results);

%% =========================================================
%  COMBINED BEFORE/AFTER METRICS
%% =========================================================

allGreedySizes = [
    T.GreedyBefore
    T.GreedyAfter
    ];

allExactSizes = [
    T.ExactBefore
    T.ExactAfter
    ];

allErrors = ...
    allGreedySizes - allExactSizes;

allRatios = ...
    allGreedySizes ./ allExactSizes;

allExactMatches = [
    T.ExactMatchBefore
    T.ExactMatchAfter
    ];

%% =========================================================
%  SUMMARY METRICS
%% =========================================================

optimalSolutionRate = ...
    100 * mean(allExactMatches);

meanAbsoluteError = ...
    mean(abs(allErrors));

medianAbsoluteError = ...
    median(abs(allErrors));

maximumAbsoluteError = ...
    max(abs(allErrors));

meanApproximationRatio = ...
    mean(allRatios);

maximumApproximationRatio = ...
    max(allRatios);

deltaAbsoluteErrors = ...
    abs(T.DeltaGreedy - T.DeltaExact);

deltaMAE = ...
    mean(deltaAbsoluteErrors);

deltaMaximumError = ...
    max(deltaAbsoluteErrors);

sameDirection = ...
    sign(T.DeltaGreedy) == sign(T.DeltaExact);

sameDirectionRate = ...
    100 * mean(sameDirection);

if std(T.DeltaGreedy) > 0 && ...
        std(T.DeltaExact) > 0

    correlationMatrix = ...
        corrcoef(T.DeltaGreedy, T.DeltaExact);

    deltaCorrelation = ...
        correlationMatrix(1, 2);
else
    deltaCorrelation = NaN;
end

%% =========================================================
%  CREATE SUMMARY TABLE
%% =========================================================

metricNames = {
    'Number of before-after comparisons'
    'Number of evaluated PDS solutions'
    'Exact optimal-solution rate (%)'
    'Mean absolute PDS-size error (nodes)'
    'Median absolute PDS-size error (nodes)'
    'Maximum absolute PDS-size error (nodes)'
    'Mean approximation ratio'
    'Maximum approximation ratio'
    'MAE between exact and greedy Delta_P'
    'Maximum difference between Delta_P values'
    'Correlation between exact and greedy Delta_P'
    'Same degradation-direction rate (%)'
    'Total execution time (seconds)'
    };

metricValues = [
    height(T)
    numel(allExactMatches)
    optimalSolutionRate
    meanAbsoluteError
    medianAbsoluteError
    maximumAbsoluteError
    meanApproximationRatio
    maximumApproximationRatio
    deltaMAE
    deltaMaximumError
    deltaCorrelation
    sameDirectionRate
    totalExecutionTime
    ];

Summary = table( ...
    metricNames, ...
    metricValues, ...
    'VariableNames', {'Metric', 'Value'});

%% =========================================================
%  SUMMARY BY NETWORK SIZE
%% =========================================================

sizeSummary = table();

uniqueN = unique(T.n);

for nIndex = 1:numel(uniqueN)

    currentN = uniqueN(nIndex);

    rows = T.n == currentN;

    localGreedy = [
        T.GreedyBefore(rows)
        T.GreedyAfter(rows)
        ];

    localExact = [
        T.ExactBefore(rows)
        T.ExactAfter(rows)
        ];

    localErrors = localGreedy - localExact;

    localMatches = localErrors == 0;

    oneSizeSummary = table( ...
        currentN, ...
        sum(rows), ...
        100 * mean(localMatches), ...
        mean(abs(localErrors)), ...
        max(abs(localErrors)), ...
        mean(localGreedy ./ localExact), ...
        'VariableNames', { ...
        'n', ...
        'Comparisons', ...
        'OptimalRatePercent', ...
        'MeanAbsoluteError', ...
        'MaximumAbsoluteError', ...
        'MeanApproximationRatio'});

    sizeSummary = [
        sizeSummary
        oneSizeSummary
        ]; %#ok<AGROW>
end

%% =========================================================
%  SAVE RESULTS
%% =========================================================

if isfile(excelFile)
    delete(excelFile);
end

writetable(T, excelFile, ...
    'Sheet', 'Detailed_Results');

writetable(Summary, excelFile, ...
    'Sheet', 'Summary');

writetable(sizeSummary, excelFile, ...
    'Sheet', 'Summary_by_n');

save(matFile, ...
    'T', ...
    'Summary', ...
    'sizeSummary', ...
    'nValues', ...
    'pValues', ...
    'qValues', ...
    'numberOfGraphs');

%% =========================================================
%  DISPLAY FINAL SUMMARY
%% =========================================================

fprintf('\n');
fprintf('=============================================\n');
fprintf('PDS VALIDATION SUMMARY\n');
fprintf('=============================================\n');

fprintf('Before-after comparisons: %d\n', ...
    height(T));

fprintf('Evaluated PDS solutions: %d\n', ...
    numel(allExactMatches));

fprintf('Exact optimal-solution rate: %.2f%%\n', ...
    optimalSolutionRate);

fprintf('Mean absolute error: %.4f nodes\n', ...
    meanAbsoluteError);

fprintf('Median absolute error: %.4f nodes\n', ...
    medianAbsoluteError);

fprintf('Maximum absolute error: %.0f nodes\n', ...
    maximumAbsoluteError);

fprintf('Mean approximation ratio: %.4f\n', ...
    meanApproximationRatio);

fprintf('Maximum approximation ratio: %.4f\n', ...
    maximumApproximationRatio);

fprintf('Delta_P mean absolute error: %.6f\n', ...
    deltaMAE);

fprintf('Delta_P maximum difference: %.6f\n', ...
    deltaMaximumError);

fprintf('Delta_P correlation: %.4f\n', ...
    deltaCorrelation);

fprintf('Same degradation direction: %.2f%%\n', ...
    sameDirectionRate);

fprintf('Total execution time: %.2f seconds\n', ...
    totalExecutionTime);

fprintf('\nDetailed results saved to:\n%s\n', ...
    excelFile);

fprintf('\nMATLAB results saved to:\n%s\n', ...
    matFile);

fprintf('=============================================\n');