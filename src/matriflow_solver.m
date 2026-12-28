function results = matriflow_solver(A, b)

% MatriFlow - General Linear System Solver
% Version 1.0
% Purpose:
% Solve linear systems A*x = b, analyze solution type,
% calculate degrees of freedom, and verify residuals.

% Input validation: A
if ~isnumeric(A) || ~ismatrix(A) || isempty(A) || ~isreal(A)
    error('MatriFlow:InvalidA', ...
        'Invalid input: A must be a non-empty real numeric matrix.')
end

if any(~isfinite(A(:)))
    error('MatriFlow:NonFiniteA', ...
        'Invalid input: A must contain finite values only.')
end

% Input validation: b
if ~isnumeric(b) || ~ismatrix(b) || isempty(b) || ...
        size(b,2) ~= 1 || ~isreal(b)
    error('MatriFlow:InvalidB', ...
        'Invalid input: b must be a non-empty real numeric column vector.')
end

if any(~isfinite(b(:)))
    error('MatriFlow:NonFiniteB', ...
        'Invalid input: b must contain finite values only.')
end

% Dimension validation
if size(A,1) ~= size(b,1)
    error('MatriFlow:DimensionMismatch', ...
        'Invalid input: A and b must have the same number of rows.')
end

% Matrix analysis
numEquations = size(A,1);
numUnknowns = size(A,2);

rankA = rank(A);
rankAugmented = rank([A b]);

% Degrees of freedom
DOF = numUnknowns - rankA;

% Initialize outputs
solution = [];
residualNorm = NaN;

% Determine system consistency and solve
if rankA ~= rankAugmented

    status = 'Inconsistent';

else

    solution = A \ b;

    residual = A*solution - b;
    residualNorm = norm(residual);

    if rankA == numUnknowns
        status = 'Unique solution';
    else
        status = 'Infinitely many solutions';
    end

end

% Store results
results.numEquations = numEquations;
results.numUnknowns = numUnknowns;
results.rankA = rankA;
results.rankAugmented = rankAugmented;
results.DOF = DOF;
results.status = status;
results.solution = solution;
results.residualNorm = residualNorm;

end
