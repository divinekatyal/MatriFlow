
function results = matriflow_feasibility(x, variableNames, tolerance)
% MatriFlow - Physical Feasibility Analyzer
% Feature 11 | Version 1.0
%
% Purpose:
% Check nonnegativity and basic physical feasibility
% of a calculated material balance solution.
%
% Inputs:
% x            - Calculated solution vector
% variableNames - Optional cell array of variable names
% tolerance    - Optional nonnegative numerical tolerance
%
% Outputs:
% results.feasible
% results.status
% results.negativeIndices
% results.negativeVariables
% results.negativeValues
% results.violationCount
% results.tolerance
% results.explanation
% results.recommendation
%
% Limitation:
% Checks nonnegativity only. Does not verify complete
% chemical or thermodynamic feasibility.

    %----------------------------------
    % Validate solution vector
    %----------------------------------

    if ~isnumeric(x) || ~isreal(x) || isempty(x) || ...
            ~isvector(x) || any(~isfinite(x(:)))
        error('MatriFlow:InvalidSolution', ...
            'x must be a nonempty, finite, real numeric vector.');
    end

    x = x(:);

    %----------------------------------
    % Default tolerance
    %----------------------------------

    if nargin < 3
        tolerance = 1e-10;
    end

    if ~isnumeric(tolerance) || ~isreal(tolerance) || ...
            ~isscalar(tolerance) || ~isfinite(tolerance) || ...
            tolerance < 0
        error('MatriFlow:InvalidTolerance', ...
            'Tolerance must be a finite nonnegative real scalar.');
    end

    %----------------------------------
    % Default variable names
    %----------------------------------

    if nargin < 2 || isempty(variableNames)

        variableNames = cell(numel(x), 1);

        for i = 1:numel(x)
            variableNames{i} = ['x' num2str(i)];
        end

    end

    %----------------------------------
    % Validate variable names
    %----------------------------------

    if ~iscell(variableNames) || ...
            numel(variableNames) ~= numel(x)
        error('MatriFlow:InvalidVariableNames', ...
            'Variable names must match the solution vector size.');
    end

    for i = 1:numel(variableNames)

        if ~ischar(variableNames{i}) || ...
                isempty(variableNames{i}) || ...
                ~isrow(variableNames{i})
            error('MatriFlow:InvalidVariableName', ...
                'Each variable name must be a nonempty character row.');
        end

    end

    variableNames = variableNames(:);

    %----------------------------------
    % Detect physically negative values
    %----------------------------------

    negativeIndices = find(x < -tolerance);

    negativeValues = x(negativeIndices);

    negativeVariables = variableNames(negativeIndices);

    violationCount = numel(negativeIndices);

    %----------------------------------
    % Classify feasibility
    %----------------------------------

    if violationCount == 0

        feasible = true;

        status = 'Physically Feasible';

        explanation = ['All solution variables satisfy ' ...
            'the nonnegativity constraint within tolerance.'];

        recommendation = ['Proceed to additional physical ' ...
            'checks such as composition bounds and process constraints.'];

    else

        feasible = false;

        status = 'Physically Infeasible';

        explanation = ['The solution contains ' ...
            num2str(violationCount) ...
            ' variable(s) below the allowed nonnegativity tolerance.'];

        recommendation = ['Review the balance equations, ' ...
            'specified values, variable definitions, and ' ...
            'assumptions that produced the solution.'];

    end

    %----------------------------------
    % Collect results
    %----------------------------------

    results.feasible = feasible;
    results.status = status;

    results.negativeIndices = negativeIndices;
    results.negativeVariables = negativeVariables;
    results.negativeValues = negativeValues;

    results.violationCount = violationCount;
    results.tolerance = tolerance;

    results.explanation = explanation;
    results.recommendation = recommendation;

end
