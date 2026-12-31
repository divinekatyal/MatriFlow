function results = matriflow_scenario( ...
    componentInBase, componentOutBase, ...
    componentInScenario, componentOutScenario, ...
    componentNames, showPlot)
% MatriFlow - Scenario / What-If Analyzer
% Feature 14
%
% Purpose:
% Compare a baseline material balance with a modified scenario.
%
% Inputs:
%   componentInBase       - Baseline inlet component flow rates
%   componentOutBase      - Baseline outlet component flow rates
%   componentInScenario   - Scenario inlet component flow rates
%   componentOutScenario  - Scenario outlet component flow rates
%   componentNames        - Cell array of component names
%   showPlot              - Optional logical scalar, default true
%
% Outputs:
%   results.base
%   results.scenario
%   results.changeIn
%   results.changeOut
%   results.changeResidual
%   results.base.balanceVerified
%   results.scenario.balanceVerified
%   results.figureHandle
%   results.status
%
% Assumption:
% All flow rates use consistent units.
%
% This function compares supplied cases. It does not solve
% a physical process model or predict outlet flow rates.

    if nargin < 5
        error('MatriFlow:NotEnoughInputs', ...
            'Five inputs are required.');
    end

    if nargin < 6
        showPlot = true;
    end

    % Validate all flow vectors
    validateFlow(componentInBase, 'componentInBase');
    validateFlow(componentOutBase, 'componentOutBase');
    validateFlow(componentInScenario, 'componentInScenario');
    validateFlow(componentOutScenario, 'componentOutScenario');

    % Convert to column vectors
    componentInBase = componentInBase(:);
    componentOutBase = componentOutBase(:);
    componentInScenario = componentInScenario(:);
    componentOutScenario = componentOutScenario(:);

    n = length(componentInBase);

    % Validate vector dimensions
    if length(componentOutBase) ~= n || ...
            length(componentInScenario) ~= n || ...
            length(componentOutScenario) ~= n

        error('MatriFlow:DimensionMismatch', ...
            'All four flow vectors must have equal lengths.');
    end

    % Validate component names
    if ~iscell(componentNames) || length(componentNames) ~= n
        error('MatriFlow:InvalidComponentNames', ...
            'componentNames must match the number of components.');
    end

    for k = 1:n
        if ~ischar(componentNames{k}) || ...
                isempty(componentNames{k}) || ...
                size(componentNames{k}, 1) ~= 1

            error('MatriFlow:InvalidComponentName', ...
                'Each component name must be a nonempty character row.');
        end
    end

    % Validate plotting option
    if ~islogical(showPlot) || ~isscalar(showPlot)
        error('MatriFlow:InvalidPlotOption', ...
            'showPlot must be a logical scalar.');
    end

    % Baseline calculations
    baseResidual = componentInBase - componentOutBase;
    baseTotalIn = sum(componentInBase);
    baseTotalOut = sum(componentOutBase);
    baseTotalResidual = baseTotalIn - baseTotalOut;

    % Scenario calculations
    scenarioResidual = componentInScenario - componentOutScenario;
    scenarioTotalIn = sum(componentInScenario);
    scenarioTotalOut = sum(componentOutScenario);
    scenarioTotalResidual = scenarioTotalIn - scenarioTotalOut;

    % Numerical tolerances
    absTol = 1e-10;
    relTol = 1e-8;

    baseScale = max(abs(componentInBase), abs(componentOutBase));
    baseAllowed = absTol + relTol .* baseScale;

    scenarioScale = max(abs(componentInScenario), ...
        abs(componentOutScenario));
    scenarioAllowed = absTol + relTol .* scenarioScale;

    baseComponentVerified = abs(baseResidual) <= baseAllowed;
    scenarioComponentVerified = abs(scenarioResidual) <= scenarioAllowed;

    baseTotalAllowed = absTol + relTol * ...
        max(abs(baseTotalIn), abs(baseTotalOut));

    scenarioTotalAllowed = absTol + relTol * ...
        max(abs(scenarioTotalIn), abs(scenarioTotalOut));

    baseTotalVerified = abs(baseTotalResidual) <= baseTotalAllowed;
    scenarioTotalVerified = abs(scenarioTotalResidual) <= scenarioTotalAllowed;

    baseVerified = all(baseComponentVerified) && baseTotalVerified;
    scenarioVerified = all(scenarioComponentVerified) && ...
        scenarioTotalVerified;

    % Baseline result structure
    results.base.componentIn = componentInBase;
    results.base.componentOut = componentOutBase;
    results.base.componentResidual = baseResidual;
    results.base.totalIn = baseTotalIn;
    results.base.totalOut = baseTotalOut;
    results.base.totalResidual = baseTotalResidual;
    results.base.componentVerified = baseComponentVerified;
    results.base.totalVerified = baseTotalVerified;
    results.base.balanceVerified = baseVerified;

    % Scenario result structure
    results.scenario.componentIn = componentInScenario;
    results.scenario.componentOut = componentOutScenario;
    results.scenario.componentResidual = scenarioResidual;
    results.scenario.totalIn = scenarioTotalIn;
    results.scenario.totalOut = scenarioTotalOut;
    results.scenario.totalResidual = scenarioTotalResidual;
    results.scenario.componentVerified = scenarioComponentVerified;
    results.scenario.totalVerified = scenarioTotalVerified;
    results.scenario.balanceVerified = scenarioVerified;

    % Changes between scenarios
    results.changeIn = componentInScenario - componentInBase;
    results.changeOut = componentOutScenario - componentOutBase;
    results.changeResidual = scenarioResidual - baseResidual;

    results.figureHandle = [];

    if baseVerified && scenarioVerified
        results.status = 'Both cases balance verified';
    elseif baseVerified && ~scenarioVerified
        results.status = 'Scenario balance not verified';
    elseif ~baseVerified && scenarioVerified
        results.status = 'Baseline balance not verified';
    else
        results.status = 'Neither case balance verified';
    end

    % Visualization
    if showPlot
        fig = figure( ...
            'Name', 'MatriFlow Scenario Comparison', ...
            'NumberTitle', 'off');

        results.figureHandle = fig;

        % Plot 1: Total inlet and outlet comparison
        subplot(2, 1, 1);

        totals = [baseTotalIn, baseTotalOut; ...
            scenarioTotalIn, scenarioTotalOut];

        bar(totals);

        set(gca, 'XTick', [1 2], ...
            'XTickLabel', {'Baseline', 'Scenario'});

        xlabel('Operating Case');
        ylabel('Total Flow Rate');
        title('Baseline vs Scenario Total Flow');

        legend('Inlet', 'Outlet', 'Location', 'best');
        grid on;

        % Plot 2: Component residual comparison
        subplot(2, 1, 2);

        residuals = [baseResidual, scenarioResidual];

        bar(residuals);

        set(gca, 'XTick', 1:n, ...
            'XTickLabel', componentNames);

        xlabel('Components');
        ylabel('Inlet - Outlet');
        title('Baseline vs Scenario Component Residuals');

        legend('Baseline', 'Scenario', 'Location', 'best');
        grid on;

        sgtitle('MatriFlow What-If Scenario Analysis');
    end
end

% Local input validation helper
function validateFlow(flow, inputName)

    if ~isnumeric(flow) || ~isreal(flow) || ...
            ~isvector(flow) || isempty(flow) || ...
            any(~isfinite(flow(:))) || any(flow(:) < 0)

        error('MatriFlow:InvalidFlow', ...
            '%s must be a nonempty finite, real, nonnegative vector.', ...
            inputName);
    end
end
