
function results = matriflow_diagnose(A, b)
% MatriFlow - Intelligent Error Diagnosis
% Feature 10 | Version 1.0
%
% Purpose:
% Diagnose common mathematical issues in a linear
% material balance system A*x = b.
%
% Inputs:
% A - Coefficient matrix
% b - Right-hand-side vector
%
% Outputs:
% results.status
% results.rankA
% results.rankAugmented
% results.dof
% results.diagnosis
% results.recommendation
% results.consistent
% results.solutionUnique
% results.zeroRows
% results.zeroRowIndices
% results.report
%
% Limitation:
% Diagnoses mathematical system properties.
% Does not identify specific physical process errors.

    %-----------------------------------
    % Validate coefficient matrix
    %-----------------------------------

    if ~isnumeric(A) || ~isreal(A) || isempty(A) || ...
            ~ismatrix(A) || any(~isfinite(A(:)))
        error('MatriFlow:InvalidMatrix', ...
            'A must be a nonempty, finite, real numeric matrix.');
    end

    %-----------------------------------
    % Validate right-hand-side vector
    %-----------------------------------

    if ~isnumeric(b) || ~isreal(b) || isempty(b) || ...
            ~isvector(b) || any(~isfinite(b(:)))
        error('MatriFlow:InvalidVector', ...
            'b must be a nonempty, finite, real numeric vector.');
    end

    b = b(:);

    [m, n] = size(A);

    if numel(b) ~= m
        error('MatriFlow:DimensionMismatch', ...
            'The number of elements in b must equal the rows of A.');
    end

    %-----------------------------------
    % Analyze matrix structure
    %-----------------------------------

    rankA = rank(A);
    rankAugmented = rank([A, b]);

    dof = n - rankA;

    consistent = (rankA == rankAugmented);

    solutionUnique = consistent && (dof == 0);

    %-----------------------------------
    % Detect zero coefficient rows
    %-----------------------------------

    zeroRowIndices = find(all(A == 0, 2));

    zeroRows = numel(zeroRowIndices);

    %-----------------------------------
    % Intelligent diagnosis
    %-----------------------------------

    if ~consistent

        status = 'Inconsistent System';

        diagnosis = ['The equations contradict one another. ' ...
            'No exact solution satisfies every equation.'];

        recommendation = ['Check equation constants, component ' ...
            'balance signs, known flow values, and duplicated ' ...
            'equations with conflicting right-hand sides.'];

    elseif dof > 0

        status = 'Underdetermined System';

        diagnosis = ['The system has fewer independent equations ' ...
            'than unknowns. Multiple solutions may exist.'];

        recommendation = ['Add independent material balance ' ...
            'equations or additional known process variables.'];

    else

        status = 'Unique Solution';

        diagnosis = ['The system is consistent and has enough ' ...
            'independent equations to determine one solution.'];

        recommendation = ['Calculate the solution and verify ' ...
            'component balances and physical feasibility.'];

    end

    %-----------------------------------
    % Zero row diagnostic
    %-----------------------------------

    if zeroRows > 0

        diagnosis = [diagnosis ' The coefficient matrix contains ' ...
            num2str(zeroRows) ' zero row(s).'];

        recommendation = [recommendation ' Inspect zero rows ' ...
            'for missing or redundant equations.'];

    end

    %-----------------------------------
    % Build diagnostic report
    %-----------------------------------

    report = struct();

    report.equationCount = m;
    report.unknownCount = n;
    report.independentEquationCount = rankA;
    report.degreesOfFreedom = dof;
    report.consistent = consistent;
    report.solutionUnique = solutionUnique;
    report.zeroRowCount = zeroRows;
    report.status = status;

    %-----------------------------------
    % Return results
    %-----------------------------------

    results.status = status;
    results.rankA = rankA;
    results.rankAugmented = rankAugmented;
    results.dof = dof;

    results.diagnosis = diagnosis;
    results.recommendation = recommendation;

    results.consistent = consistent;
    results.solutionUnique = solutionUnique;

    results.zeroRows = zeroRows;
    results.zeroRowIndices = zeroRowIndices;

    results.report = report;

end
