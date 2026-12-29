
function results = matriflow_stream_diagram(F1, F2, F3, showPlot)
% MatriFlow - Material Balance Stream Diagram Generator
% Feature 12
%
% Purpose:
% Generate a schematic two-feed, one-outlet mixer diagram
% and verify its total material balance.
%
% Inputs:
%   F1      - Flow rate of feed 1 (nonnegative finite scalar)
%   F2      - Flow rate of feed 2 (nonnegative finite scalar)
%   F3      - Flow rate of outlet (nonnegative finite scalar)
%   showPlot - true to display diagram, false to suppress plot
%              Optional; default is true
%
% Outputs:
%   results.feed1
%   results.feed2
%   results.outlet
%   results.expectedOutlet
%   results.residual
%   results.balanceVerified
%   results.status
%   results.figureHandle
%
% Balance equation:
%   F1 + F2 = F3

    if nargin < 3
        error('MatriFlow:NotEnoughInputs', ...
            'F1, F2, and F3 must be provided.');
    end

    if nargin < 4
        showPlot = true;
    end

    % Validate each flow rate independently
    flowInputs = {F1, F2, F3};
    flowNames = {'F1', 'F2', 'F3'};

    for k = 1:3
        value = flowInputs{k};

        if ~isnumeric(value) || ~isreal(value) || ...
                ~isscalar(value) || ~isfinite(value) || value < 0
            error('MatriFlow:InvalidFlowRate', ...
                '%s must be a finite, real, nonnegative numeric scalar.', ...
                flowNames{k});
        end
    end

    % Validate plotting option
    if ~islogical(showPlot) || ~isscalar(showPlot)
        error('MatriFlow:InvalidPlotOption', ...
            'showPlot must be a logical scalar: true or false.');
    end

    % Calculate material balance
    expectedOutlet = F1 + F2;
    residual = expectedOutlet - F3;

    % Numerical tolerance
    absTol = 1e-10;
    relTol = 1e-8;

    scale = max([abs(expectedOutlet), abs(F3)]);
    allowedError = absTol + relTol * scale;

    balanceVerified = abs(residual) <= allowedError;

    % Store results
    results.feed1 = F1;
    results.feed2 = F2;
    results.outlet = F3;
    results.expectedOutlet = expectedOutlet;
    results.residual = residual;
    results.balanceVerified = balanceVerified;
    results.figureHandle = [];

    if balanceVerified
        results.status = 'Material balance verified';
    else
        results.status = 'Material balance not verified';
    end

    % Draw schematic if requested
    if showPlot
        fig = figure('Name', 'MatriFlow Stream Diagram', ...
            'NumberTitle', 'off');

        results.figureHandle = fig;

        axesHandle = axes('Parent', fig);
        hold(axesHandle, 'on');

        % Mixer symbol
        rectangle(axesHandle, ...
            'Position', [4.3, 2.2, 1.4, 1.4], ...
            'Curvature', [1, 1], ...
            'LineWidth', 2);

        % Feed 1 arrow
        quiver(axesHandle, 0.8, 3.7, 3.5, -0.8, 0, ...
            'LineWidth', 2, 'MaxHeadSize', 0.3);

        % Feed 2 arrow
        quiver(axesHandle, 0.8, 1.3, 3.5, 0.8, 0, ...
            'LineWidth', 2, 'MaxHeadSize', 0.3);

        % Outlet arrow
        quiver(axesHandle, 5.7, 2.9, 3.2, 0, 0, ...
            'LineWidth', 2, 'MaxHeadSize', 0.3);

        % Labels
        text(axesHandle, 0.8, 4.0, ...
            sprintf('Feed 1: %.4g', F1), ...
            'FontSize', 11);

        text(axesHandle, 0.8, 0.8, ...
            sprintf('Feed 2: %.4g', F2), ...
            'FontSize', 11);

        text(axesHandle, 7.0, 3.2, ...
            sprintf('Outlet: %.4g', F3), ...
            'FontSize', 11);

        text(axesHandle, 4.55, 2.75, 'MIXER', ...
            'FontWeight', 'bold');

        title(axesHandle, 'MatriFlow Material Balance Stream Diagram');

        axis(axesHandle, [0 10 0 5]);
        axis(axesHandle, 'equal');
        axis(axesHandle, 'off');

        hold(axesHandle, 'off');
    end
end
