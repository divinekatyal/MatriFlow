function results = matriflow_workflow(A, b)
% MatriFlow - Integrated Material Balance Workflow
% Feature 9 | Version 1.0
%
% Purpose:
% Analyze, classify, solve, and verify a linear
% material balance equation system A*x = b.
%
% Inputs:
% A - Coefficient matrix
% b - Right-hand-side vector
%
% Outputs:
% results.consistent
% results.rankA
% results.rankAugmented
% results.dof
% results.status
% results.solution
% results.residual
% results.residualNorm
% results.balanceVerified
% results.report
%
% Limitation:
% This workflow handles linear systems. It does not
% independently establish physical feasibility.

    %-------------------------------
    % Input validation
    %-------------------------------

    if ~isnumeric(A) || ~isreal(A) || isempty(A) || ...
            ~ismatrix(A) || any(~isfinite(A(:)))
        error('MatriFlow:InvalidMatrix', ...
            'A must be a nonempty, finite, real numeric matrix.');
    end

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

    %-------------------------------
    % Degree of freedom analysis
    %-------------------------------

    rankA = rank(A);
    dof = n - rankA;

    %-------------------------------
    % Consistency analysis
    %-------------------------------

    rankAugmented = rank([A, b]);

    consistent = (rankA == rankAugmented);

    %-------------------------------
    % Initialize outputs
    %-------------------------------

    solution = [];
    residual = [];
    residualNorm = NaN;
    balanceVerified = false;

    %-------------------------------
    % Classify and solve
    %-------------------------------

    if ~consistent

        status = 'Inconsistent System';

    elseif dof == 0

        status = 'Unique Solution';

        solution = A \ b;

        residual = A * solution - b;

        residualNorm = norm(residual);

        balanceVerified = ...
            residualNorm <= 1e-10 * ...
            (1 + norm(A, 'fro') * norm(solution) + norm(b));

    else

        status = 'Underdetermined System';

        % A solution can be computed, but it is not unique.
        solution = A \ b;

        residual = A * solution - b;

        residualNorm = norm(residual);

        balanceVerified = ...
            residualNorm <= 1e-10 * ...
            (1 + norm(A, 'fro') * norm(solution) + norm(b));

    end

    %-------------------------------
    % Unified diagnostic report
    %-------------------------------

    report = struct();

    report.equationCount = m;
    report.unknownCount = n;
    report.independentEquationCount = rankA;
    report.degreesOfFreedom = dof;
    report.consistent = consistent;
    report.status = status;
    report.balanceVerified = balanceVerified;

    %-------------------------------
    % Collect final results
    %-------------------------------

    results.rankA = rankA;
    results.rankAugmented = rankAugmented;
    results.dof = dof;
    results.consistent = consistent;
    results.status = status;
    results.solution = solution;
    results.residual = residual;
    results.residualNorm = residualNorm;
    results.balanceVerified = balanceVerified;
    results.report = report;

end
