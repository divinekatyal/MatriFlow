function results = matriflow_visualize_results( ...
    componentIn, componentOut, componentNames, showPlot)
% MatriFlow - Material Balance Results Visualization
% Feature 13
%
% Purpose:
% Compare inlet and outlet component flow rates,
% calculate component-wise residuals, and visualize results.
%
% Inputs:
%   componentIn   - Vector of inlet component flow rates
%   componentOut  - Vector of outlet component flow rates
%   componentNames - Cell array of component names
%   showPlot      - Logical scalar (optional, default true)
%
% Outputs:
%   results.componentIn
%   results.componentOut
%   results.componentResidual
%   results.totalIn
%   results.totalOut
%   results.totalResidual
%   results.componentVerified
%   results.balanceVerified
%   results.status
%   results.figureHandle
%
% Assumption:
% Component flow rates are nonnegative and expressed
% in consistent units.

    if nargin < 3
        error('MatriFlow:NotEnoughInputs', ...
            'Three inputs are required.');
    end

    if nargin < 4
        showPlot = true;
    end

    % Validate inlet flow vector
    if ~isnumeric(componentIn) || ~isreal(componentIn) || ...
            ~isvector(componentIn) || isempty(componentIn) || ...
            any(~isfinite(componentIn(:))) || ...
            any(componentIn(:) < 0)

        error('MatriFlow:InvalidInputFlow', ...
            'componentIn must be a nonempty finite, real, nonnegative vector.');
    end

    % Validate outlet flow vector
    if ~isnumeric(componentOut) || ~isreal(componentOut) || ...
            ~isvector(componentOut) || isempty(componentOut) || ...
            any(~isfinite(componentOut(:))) || ...
            any(componentOut(:) < 0)

        error('MatriFlow:InvalidOutputFlow', ...
            'componentOut must be a nonempty finite, real, nonnegative vector.');
    end

    % Convert vectors to column form
    componentIn = componentIn(:);
    componentOut = componentOut(:);

    % Validate dimensions
    if length(componentIn) ~= length(componentOut)
        error('MatriFlow:DimensionMismatch', ...
            'Inlet and outlet component vectors must have equal lengths.');
    end

    % Validate component names
    if ~iscell(componentNames) || ...
            length(componentNames) ~= length(componentIn)

        error('MatriFlow:InvalidComponentNames', ...
            'componentNames must be a cell array matching the component count.');
    end

    for k = 1:length(componentNames)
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

    % Calculate component balances
    componentResidual = componentIn - componentOut;

    % Calculate total balances
    totalIn = sum(componentIn);
    totalOut = sum(componentOut);
    totalResidual = totalIn - totalOut;

    % Numerical tolerances
    absTol = 1e-10;
    relTol = 1e-8;

    componentScale = max(abs(componentIn), abs(componentOut));
    componentAllowedError = absTol + relTol .* componentScale;

    componentVerified = ...
        abs(componentResidual) <= componentAllowedError;

    totalScale = max(abs(totalIn), abs(totalOut));
    totalAllowedError = absTol + relTol * totalScale;

    totalVerified = abs(totalResidual) <= totalAllowedError;

    balanceVerified = all(componentVerified) && totalVerified;

    % Store numerical results
    results.componentIn = componentIn;
    results.componentOut = componentOut;
    results.componentResidual = componentResidual;
    results.totalIn = totalIn;
    results.totalOut = totalOut;
    results.totalResidual = totalResidual;
    results.componentVerified = componentVerified;
    results.totalVerified = totalVerified;
    results.balanceVerified = balanceVerified;
    results.figureHandle = [];

    if balanceVerified
        results.status = 'Material balance verified';
    else
        results.status = 'Material balance not verified';
    end

    % Visualization
    if showPlot

        fig = figure( ...
            'Name', 'MatriFlow Results Visualization', ...
            'NumberTitle', 'off');

        results.figureHandle = fig;

        % Plot 1: Inlet vs outlet component flow rates
        subplot(2, 1, 1);

        flowData = [componentIn, componentOut];

        bar(flowData);

        set(gca, ...
            'XTick', 1:length(componentNames), ...
            'XTickLabel', componentNames);

        xlabel('Components');
        ylabel('Flow Rate');
        title('Inlet vs Outlet Component Flow Rates');

        legend('Inlet', 'Outlet', 'Location', 'best');
        grid on;

        % Plot 2: Component material balance residuals
        subplot(2, 1, 2);

        bar(componentResidual);
        hold on;

        plot([0, length(componentNames) + 1], [0, 0], ...
            'k--', 'LineWidth', 1.5);

        hold off;

        set(gca, ...
            'XTick', 1:length(componentNames), ...
            'XTickLabel', componentNames);

        xlabel('Components');
        ylabel('Inlet - Outlet');
        title('Component Material Balance Residuals');

        grid on;

        % Overall title
        if balanceVerified
            sgtitle('MatriFlow: Material Balance Verified');
        else
            sgtitle('MatriFlow: Material Balance Not Verified');
        end
    end
end
