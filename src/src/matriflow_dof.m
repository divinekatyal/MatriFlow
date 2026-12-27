function results = matriflow_dof(numUnknowns, numEquations)

% MatriFlow - Degrees of Freedom Analyzer
% Version 1.0
% Purpose: Estimate degrees of freedom from unknowns
% and independent equations.

% Input validation
if numUnknowns < 0 || mod(numUnknowns,1) ~= 0
    error('Invalid input: Number of unknowns must be a non-negative integer.')
end

if numEquations < 0 || mod(numEquations,1) ~= 0
    error('Invalid input: Number of equations must be a non-negative integer.')
end

% Degrees of Freedom calculation
DOF = numUnknowns - numEquations;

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
results.DOF = DOF;
results.status = status;

end
