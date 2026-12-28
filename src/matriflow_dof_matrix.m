function results = matriflow_dof_matrix(A)

% MatriFlow - Matrix-Based DOF Analyzer
% Version 2.0
% Purpose: Analyze equation independence using matrix rank

% Input validation
if ~isnumeric(A) || ~ismatrix(A) || isempty(A)
    error('Invalid input: A must be a non-empty numeric matrix.')
end

if any(~isfinite(A(:)))
    error('Invalid input: Matrix A must contain finite values only.')
end

% Number of unknowns
numUnknowns = size(A, 2);

% Number of equations
numEquations = size(A, 1);

% Number of independent equations
independentEquations = rank(A);

% Degrees of freedom
DOF = numUnknowns - independentEquations;

% Classification
if DOF == 0
    status = 'Exactly specified';
elseif DOF > 0
    status = 'Underdetermined';
else
    status = 'Overdetermined';
end

% Store results
results.numUnknowns = numUnknowns;
results.numEquations = numEquations;
results.independentEquations = independentEquations;
results.DOF = DOF;
results.status = status;

end
