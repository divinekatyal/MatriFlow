function results = industrial_process_demo(showPlots, saveReport)
% INDUSTRIAL_PROCESS_DEMO
% Three-component industrial material balance with recycle and purge.
%
% Run:
%   results = industrial_process_demo;
%
% Run without plots or report:
%   results = industrial_process_demo(false, false);

    if nargin < 1 || isempty(showPlots)
        showPlots = true;
    end

    if nargin < 2 || isempty(saveReport)
        saveReport = true;
    end

    if ~islogical(showPlots) || ~isscalar(showPlots) || ...
       ~islogical(saveReport) || ~isscalar(saveReport)
        error('IndustrialDemo:InvalidOptions', ...
            'Options must be logical scalar values.');
    end

    % Locate project folders
    thisFile = mfilename('fullpath');
    examplesDir = fileparts(thisFile);
    projectRoot = fileparts(examplesDir);
    srcDir = fullfile(projectRoot, 'src');
    resultsDir = fullfile(projectRoot, 'results');

    if ~isfolder(srcDir)
        error('IndustrialDemo:MissingSourceFolder', ...
            'The src folder was not found.');
    end

    if ~isfolder(resultsDir)
        mkdir(resultsDir);
    end

    addpath(srcDir);

    % Required MatriFlow functions
    requiredFunctions = { ...
        'matriflow_multistream_mixer', ...
        'matriflow_workflow', ...
        'matriflow_dof_matrix', ...
        'matriflow_consistency', ...
        'matriflow_balance_check', ...
        'matriflow_feasibility', ...
        'matriflow_scenario', ...
        'matriflow_sensitivity'};

    for k = 1:numel(requiredFunctions)
        if exist(requiredFunctions{k}, 'file') ~= 2
            error('IndustrialDemo:MissingFunction', ...
                'Missing function: %s', requiredFunctions{k});
        end
    end

    %----------------------------------------------------------
    % PROCESS DEFINITION
    %----------------------------------------------------------

    componentNames = {'A'; 'B'; 'C'};

    freshFeed = [100; 60; 40];

    productFraction = [0.80; 0.30; 0.10];
    recycleFraction = [0.15; 0.60; 0.70];
    purgeFraction = [0.05; 0.10; 0.20];

    splitSum = productFraction + recycleFraction + purgeFraction;

    if any(abs(splitSum - 1) > 1e-12)
        error('IndustrialDemo:InvalidSplitFractions', ...
            'Split fractions must sum to one.');
    end

    %----------------------------------------------------------
    % BASELINE CASE
    %----------------------------------------------------------

    baseline = calculateCase( ...
        freshFeed, productFraction, recycleFraction, ...
        purgeFraction);

    %----------------------------------------------------------
    % 10 PERCENT HIGHER FRESH FEED SCENARIO
    %----------------------------------------------------------

    scenarioFreshFeed = 1.10 .* freshFeed;

    scenario = calculateCase( ...
        scenarioFreshFeed, productFraction, recycleFraction, ...
        purgeFraction);

    %----------------------------------------------------------
    % SCENARIO COMPARISON
    % Overall balance: Fresh feed = Product + Purge
    %----------------------------------------------------------

    scenarioComparison = matriflow_scenario( ...
        baseline.freshFeed, ...
        baseline.productFlow + baseline.purgeFlow, ...
        scenario.freshFeed, ...
        scenario.productFlow + scenario.purgeFlow, ...
        componentNames, false);

    %----------------------------------------------------------
    % SENSITIVITY ANALYSIS
    %----------------------------------------------------------

    sensitivity = matriflow_sensitivity( ...
        baseline.freshFeed, ...
        baseline.productFlow + baseline.purgeFlow, ...
        componentNames, 1.0, false);

    %----------------------------------------------------------
    % COLLECT RESULTS
    %----------------------------------------------------------

    results.project = 'MatriFlow';
    results.caseDescription = ...
        'Three-component steady-state process with recycle and purge';

    results.units = 'kg/h';
    results.componentNames = componentNames;

    results.baseline = baseline;
    results.scenario = scenario;
    results.scenarioComparison = scenarioComparison;
    results.sensitivity = sensitivity;

    results.assumptions = { ...
        'Steady-state operation'; ...
        'No chemical reaction'; ...
        'No accumulation'; ...
        'No material loss outside defined streams'; ...
        'Fixed component split fractions'; ...
        'All flows measured in kg/h'};

    results.limitations = { ...
        'Separator split fractions are assumed inputs.'; ...
        'No separator equipment model is included.'; ...
        'No thermodynamic or kinetic calculations are performed.'; ...
        'Sensitivity analysis holds outlet flows fixed.'};

    %----------------------------------------------------------
    % DISPLAY RESULTS
    %----------------------------------------------------------

    fprintf('\n============================================\n');
    fprintf('       MATRIFLOW INDUSTRIAL CASE STUDY\n');
    fprintf('============================================\n');

    fprintf('\nBASELINE PROCESS\n');
    displayCase(baseline);

    fprintf('\n10 PERCENT HIGHER FRESH FEED SCENARIO\n');
    displayCase(scenario);

    fprintf('\nSCENARIO COMPARISON\n');
    fprintf('%s\n', scenarioComparison.status);

    fprintf('\nSENSITIVITY ANALYSIS\n');

    for k = 1:numel(componentNames)
        fprintf('Component %s: %.4f\n', ...
            componentNames{k}, sensitivity.sensitivity(k));
    end

    fprintf('Most sensitive component: %s\n', ...
        sensitivity.mostSensitiveComponent);

    %----------------------------------------------------------
    % VISUALIZATIONS
    %----------------------------------------------------------

    results.figureHandles = [];

    if showPlots

        % Figure 1: Stream comparison
        fig1 = figure( ...
            'Name', 'MatriFlow Industrial Stream Comparison', ...
            'NumberTitle', 'off');

        streamMatrix = [ ...
            baseline.freshFeed, ...
            baseline.recycleFlow, ...
            baseline.mixedFlow, ...
            baseline.productFlow, ...
            baseline.purgeFlow];

        bar(streamMatrix);

        set(gca, 'XTick', 1:3, ...
            'XTickLabel', componentNames);

        xlabel('Component');
        ylabel('Flow Rate (kg/h)');
        title('Baseline Component Stream Flow Rates');

        legend({'Fresh Feed', 'Recycle', 'Mixed', ...
            'Product', 'Purge'}, 'Location', 'best');

        grid on;

        % Figure 2: Process flow diagram
        fig2 = figure( ...
            'Name', 'MatriFlow Industrial Process Diagram', ...
            'NumberTitle', 'off');

        drawProcessDiagram(gca, baseline);

        results.figureHandles = [fig1, fig2];

        if saveReport
            saveas(fig1, fullfile(resultsDir, ...
                'industrial_stream_comparison.png'));

            saveas(fig2, fullfile(resultsDir, ...
                'industrial_process_diagram.png'));
        end
    end

    %----------------------------------------------------------
    % SAVE REPORT
    %----------------------------------------------------------

    results.reportPath = '';

    if saveReport
        reportPath = fullfile(resultsDir, ...
            'industrial_process_results.txt');

        writeReport(reportPath, results);

        results.reportPath = reportPath;

        fprintf('\nReport saved: %s\n', reportPath);
    end

    fprintf('\nIndustrial process demonstration completed.\n');

end


%==============================================================
% CALCULATE ONE PROCESS CASE
%==============================================================

function data = calculateCase( ...
    fresh, productFraction, recycleFraction, purgeFraction)

    % Recycle equation:
    % R = r(F + R)
    % (1-r)R = rF

    A = diag(1 - recycleFraction);
    b = recycleFraction .* fresh;

    workflow = matriflow_workflow(A, b);

    if ~workflow.consistent || ...
       ~strcmp(workflow.status, 'Unique Solution')
        error('IndustrialDemo:RecycleSolutionFailed', ...
            'Recycle system did not produce a unique solution.');
    end

    recycle = workflow.solution;
    mixed = fresh + recycle;

    product = productFraction .* mixed;
    purge = purgeFraction .* mixed;

    % DOF and consistency analysis
    dof = matriflow_dof_matrix(A);
    consistency = matriflow_consistency(A, b);

    % Fresh feed and recycle mixing
    feedRates = [sum(fresh); sum(recycle)];

    feedCompositions = [ ...
        (fresh ./ sum(fresh))'; ...
        (recycle ./ sum(recycle))'];

    mixer = matriflow_multistream_mixer( ...
        feedRates, feedCompositions);

    mixerResidual = mixer.componentFlows(:) - mixed;

    % Separator balance
    separatorBalance = matriflow_balance_check( ...
        sum(mixed), ...
        sum(product + recycle + purge), ...
        mixed, ...
        product + recycle + purge);

    % Overall external process balance
    overallBalance = matriflow_balance_check( ...
        sum(fresh), ...
        sum(product + purge), ...
        fresh, ...
        product + purge);

    % Nonnegativity feasibility
    variableNames = { ...
        'Recycle_A'; 'Recycle_B'; 'Recycle_C'; ...
        'Mixed_A'; 'Mixed_B'; 'Mixed_C'; ...
        'Product_A'; 'Product_B'; 'Product_C'; ...
        'Purge_A'; 'Purge_B'; 'Purge_C'};

    feasibility = matriflow_feasibility( ...
        [recycle; mixed; product; purge], variableNames);

    % Store process results
    data.freshFeed = fresh;
    data.recycleFlow = recycle;
    data.mixedFlow = mixed;
    data.productFlow = product;
    data.purgeFlow = purge;

    data.totalFreshFeed = sum(fresh);
    data.totalRecycle = sum(recycle);
    data.totalMixed = sum(mixed);
    data.totalProduct = sum(product);
    data.totalPurge = sum(purge);

    data.recycleMatrix = A;
    data.recycleRHS = b;

    data.workflow = workflow;
    data.dof = dof;
    data.consistency = consistency;

    data.mixer = mixer;
    data.mixerResidual = mixerResidual;

    data.separatorBalance = separatorBalance;
    data.overallBalance = overallBalance;
    data.feasibility = feasibility;

    data.verified = ...
        workflow.balanceVerified && ...
        consistency.consistent && ...
        dof.DOF == 0 && ...
        mixer.balanceVerified && ...
        all(abs(mixerResidual) < 1e-8) && ...
        separatorBalance.balanceVerified && ...
        overallBalance.balanceVerified && ...
        feasibility.feasible;

end


%==============================================================
% DISPLAY CASE RESULTS
%==============================================================

function displayCase(data)

    fprintf('Fresh feed: %.4f kg/h\n', data.totalFreshFeed);
    fprintf('Recycle:    %.4f kg/h\n', data.totalRecycle);
    fprintf('Mixed:      %.4f kg/h\n', data.totalMixed);
    fprintf('Product:    %.4f kg/h\n', data.totalProduct);
    fprintf('Purge:      %.4f kg/h\n', data.totalPurge);

    fprintf('\nComponent flow rates (kg/h)\n');
    fprintf('Component     Fresh      Recycle      Product      Purge\n');

    names = {'A', 'B', 'C'};

    for k = 1:3
        fprintf('%-8s %11.4f %11.4f %11.4f %11.4f\n', ...
            names{k}, ...
            data.freshFeed(k), ...
            data.recycleFlow(k), ...
            data.productFlow(k), ...
            data.purgeFlow(k));
    end

    fprintf('\nRecycle equation status: %s\n', ...
        data.workflow.status);

    % IMPORTANT: Existing DOF analyzer field is DOF
    fprintf('Degrees of freedom: %d\n', data.dof.DOF);

    fprintf('Consistency: %s\n', data.consistency.status);
    fprintf('Overall balance: %s\n', data.overallBalance.status);
    fprintf('Separator balance: %s\n', data.separatorBalance.status);
    fprintf('Physical feasibility: %s\n', data.feasibility.status);

    fprintf('All process checks passed: %d\n', data.verified);

end


%==============================================================
% DRAW PROCESS FLOW DIAGRAM
%==============================================================

function drawProcessDiagram(ax, data)

    cla(ax);
    hold(ax, 'on');

    axis(ax, [0 10 0 7]);
    axis(ax, 'off');

    rectangle(ax, 'Position', [2 3 1.5 1], ...
        'Curvature', 0.1, 'LineWidth', 1.5);

    rectangle(ax, 'Position', [5 3 1.7 1], ...
        'Curvature', 0.1, 'LineWidth', 1.5);

    text(ax, 2.75, 3.5, 'Mixer', ...
        'HorizontalAlignment', 'center');

    text(ax, 5.85, 3.5, 'Separator', ...
        'HorizontalAlignment', 'center');

    % Fresh feed
    quiver(ax, 0.5, 3.5, 1.4, 0, 0, ...
        'LineWidth', 1.5, 'MaxHeadSize', 0.5);

    text(ax, 0.5, 4.0, ...
        sprintf('Fresh: %.1f kg/h', data.totalFreshFeed));

    % Mixed stream
    quiver(ax, 3.5, 3.5, 1.4, 0, 0, ...
        'LineWidth', 1.5, 'MaxHeadSize', 0.5);

    text(ax, 3.5, 4.0, ...
        sprintf('Mixed: %.1f kg/h', data.totalMixed));

    % Product
    quiver(ax, 6.8, 3.7, 1.4, 1.5, 0, ...
        'LineWidth', 1.5, 'MaxHeadSize', 0.5);

    text(ax, 8.0, 5.5, ...
        sprintf('Product: %.1f kg/h', data.totalProduct));

    % Purge
    quiver(ax, 6.8, 3.3, 1.4, -1.5, 0, ...
        'LineWidth', 1.5, 'MaxHeadSize', 0.5);

    text(ax, 8.0, 1.5, ...
        sprintf('Purge: %.1f kg/h', data.totalPurge));

    % Recycle loop
    plot(ax, [5.8 5.8 2.75 2.75], ...
        [2.8 1.0 1.0 2.8], 'LineWidth', 1.5);

    quiver(ax, 2.75, 1.5, 0, 1.1, 0, ...
        'LineWidth', 1.5, 'MaxHeadSize', 0.5);

    text(ax, 3.6, 0.65, ...
        sprintf('Recycle: %.1f kg/h', data.totalRecycle), ...
        'HorizontalAlignment', 'center');

    title(ax, 'Three-Component Recycle and Purge Process');

    hold(ax, 'off');

end


%==============================================================
% WRITE ENGINEERING REPORT
%==============================================================

function writeReport(reportPath, results)

    fid = fopen(reportPath, 'w');

    if fid == -1
        error('IndustrialDemo:ReportWriteFailed', ...
            'Could not create the report file.');
    end

    cleanup = onCleanup(@() fclose(fid));

    fprintf(fid, 'MATRIFLOW INDUSTRIAL PROCESS REPORT\n');
    fprintf(fid, '==================================\n\n');

    fprintf(fid, '%s\n\n', results.caseDescription);

    caseNames = {'BASELINE', '10 PERCENT HIGHER FRESH FEED'};
    caseData = {results.baseline, results.scenario};

    for k = 1:2

        d = caseData{k};

        fprintf(fid, '%s\n', caseNames{k});

        fprintf(fid, 'Fresh feed: %.6f kg/h\n', d.totalFreshFeed);
        fprintf(fid, 'Recycle: %.6f kg/h\n', d.totalRecycle);
        fprintf(fid, 'Mixed: %.6f kg/h\n', d.totalMixed);
        fprintf(fid, 'Product: %.6f kg/h\n', d.totalProduct);
        fprintf(fid, 'Purge: %.6f kg/h\n\n', d.totalPurge);

        fprintf(fid, ...
            'Component    Fresh       Recycle     Product     Purge\n');

        for j = 1:3
            fprintf(fid, '%-10s %10.4f %10.4f %10.4f %10.4f\n', ...
                results.componentNames{j}, ...
                d.freshFeed(j), d.recycleFlow(j), ...
                d.productFlow(j), d.purgeFlow(j));
        end

        fprintf(fid, '\nDOF: %d\n', d.dof.DOF);
        fprintf(fid, 'Overall balance verified: %d\n', ...
            d.overallBalance.balanceVerified);

        fprintf(fid, 'Separator balance verified: %d\n', ...
            d.separatorBalance.balanceVerified);

        fprintf(fid, 'Physical feasibility: %d\n', ...
            d.feasibility.feasible);

        fprintf(fid, 'All checks passed: %d\n\n', d.verified);

    end

    fprintf(fid, 'SCENARIO COMPARISON\n');
    fprintf(fid, '%s\n\n', results.scenarioComparison.status);

    fprintf(fid, 'SENSITIVITY COEFFICIENTS\n');

    for k = 1:3
        fprintf(fid, '%s: %.6f\n', ...
            results.componentNames{k}, ...
            results.sensitivity.sensitivity(k));
    end

    fprintf(fid, '\nASSUMPTIONS\n');

    for k = 1:numel(results.assumptions)
        fprintf(fid, '- %s\n', results.assumptions{k});
    end

    fprintf(fid, '\nLIMITATIONS\n');

    for k = 1:numel(results.limitations)
        fprintf(fid, '- %s\n', results.limitations{k});
    end

end

