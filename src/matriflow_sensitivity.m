
function results = matriflow_sensitivity( ...
    componentIn, componentOut, componentNames, perturbation, showPlot)
% MatriFlow - Material Balance Sensitivity Analyzer
% Feature 15
%
% Purpose:
% Perturb each inlet component independently and determine
% how the component and total material balance residuals change.
%
% Inputs:
%   componentIn   - Baseline inlet component flow rates
%   componentOut  - Baseline outlet component flow rates
%   componentNames - Cell array of component names
%   perturbation - Positive absolute inlet change (flow units)
%   showPlot      - Optional logical scalar, default true
%
% Outputs:
%   results.base.componentResidual
%   results.base.totalResidual
%   results.base.balanceVerified
%   results.perturbedIn
%   results.perturbedResidual
%   results.perturbedTotalResidual
%   results.changeComponentResidual
%   results.changeTotalResidual
%   results.sensitivity
%   results.figureHandle
%   results.status
%
% Assumption:
% Each inlet component is increased by the same absolute
% perturbation, one at a time. Outlet flows remain fixed.
%
% Sensitivity definition:
%   Change in total residual / inlet perturbation
%
% This is a balance-response diagnostic, not a process
% model predicting new outlet flow rates.

    if nargin < 4
        error('MatriFlow:NotEnoughInputs', ...
            'Four inputs are required.');
    end

    if nargin < 5
        showPlot = true;
    end

    % Validate inlet vector
    validateFlow(componentIn, 'componentIn');

    % Validate outlet vector
    validateFlow(componentOut, 'componentOut');

    % Validate perturbation
    if ~isnumeric(perturbation) || ~isreal(perturbation) || ...
            ~isscalar(perturbation) || ~isfinite(perturbation) || ...
            perturbation <= 0
        error('MatriFlow:InvalidPerturbation', ...
            'perturbation must be a positive finite numeric scalar.');
    end

    % Convert to column vectors
    componentIn = componentIn(:);
    componentOut = componentOut(:);

    n = length(componentIn);

    % Validate vector dimensions
    if length(componentOut) ~= n
        error('MatriFlow:DimensionMismatch', ...
            'Inlet and outlet vectors must have equal lengths.');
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

    % Baseline balance
    baseResidual = componentIn - componentOut;
    baseTotalIn = sum(componentIn);
    baseTotalOut = sum(componentOut);
    baseTotalResidual = baseTotalIn - baseTotalOut;

    absTol = 1e-10;
    relTol = 1e-8;

    baseComponentScale = max(abs(componentIn), abs(componentOut));
    baseComponentAllowed = absTol + relTol .* baseComponentScale;

    baseComponentVerified = ...
        abs(baseResidual) <= baseComponentAllowed;

    baseTotalAllowed = absTol + relTol * ...
        max(abs(baseTotalIn), abs(baseTotalOut));

    baseTotalVerified = abs(baseTotalResidual) <= baseTotalAllowed;

    baseVerified = all(baseComponentVerified) && baseTotalVerified;

    % Each column represents one independent inlet perturbation
    perturbedIn = repmat(componentIn, 1, n);
    perturbedResidual = zeros(n, n);
    perturbedTotalResidual = zeros(1, n);

    changeComponentResidual = zeros(n, n);
    changeTotalResidual = zeros(1, n);

    sensitivity = zeros(1, n);

    for k = 1:n

        % Increase only component k
        perturbedIn(k, k) = componentIn(k) + perturbation;

        % Calculate new component residuals
        perturbedResidual(:, k) = ...
            perturbedIn(:, k) - componentOut;

        % Calculate new total residual
        perturbedTotalResidual(k) = ...
            sum(perturbedIn(:, k)) - sum(componentOut);

        % Change relative to baseline
        changeComponentResidual(:, k) = ...
            perturbedResidual(:, k) - baseResidual;

        changeTotalResidual(k) = ...
            perturbedTotalResidual(k) - baseTotalResidual;

        % Finite perturbation sensitivity
        sensitivity(k) = ...
            changeTotalResidual(k) / perturbation;
    end

    % Store baseline values
    results.base.componentIn = componentIn;
    results.base.componentOut = componentOut;
    results.base.componentResidual = baseResidual;
    results.base.totalIn = baseTotalIn;
    results.base.totalOut = baseTotalOut;
    results.base.totalResidual = baseTotalResidual;
    results.base.componentVerified = baseComponentVerified;
    results.base.totalVerified = baseTotalVerified;
    results.base.balanceVerified = baseVerified;

    % Store sensitivity analysis
    results.perturbedIn = perturbedIn;
    results.perturbedResidual = perturbedResidual;
    results.perturbedTotalResidual = perturbedTotalResidual;
    results.changeComponentResidual = changeComponentResidual;
    results.changeTotalResidual = changeTotalResidual;
    results.sensitivity = sensitivity;
    results.perturbation = perturbation;
    results.figureHandle = [];

    [~, mostSensitiveIndex] = max(abs(sensitivity));

    results.mostSensitiveComponent = ...
        componentNames{mostSensitiveIndex};

    results.status = ...
        'Inlet perturbation sensitivity analysis completed';

    % Visualization
    if showPlot

        fig = figure( ...
            'Name', 'MatriFlow Sensitivity Analysis', ...
            'NumberTitle', 'off');

        results.figureHandle = fig;

        % Plot 1: Change in total balance residual
        subplot(2, 1, 1);

        bar(changeTotalResidual);

        set(gca, ...
            'XTick', 1:n, ...
            'XTickLabel', componentNames);

        xlabel('Perturbed Inlet Component');
        ylabel('Change in Total Residual');
        title('Effect of Inlet Perturbation on Total Balance');

        grid on;

        % Plot 2: Sensitivity coefficients
        subplot(2, 1, 2);

        bar(sensitivity);

        set(gca, ...
            'XTick', 1:n, ...
            'XTickLabel', componentNames);

        xlabel('Perturbed Inlet Component');
        ylabel('Sensitivity Coefficient');
        title('Total Residual Sensitivity');

        grid on;

        sgtitle('MatriFlow Sensitivity Analysis');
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
