function results = matriflow_consistency(A, b)

% MatriFlow - Matrix Consistency Analyzer
% Version 1.0
% Purpose: Check consistency of a linear equation system A*x = b

% Input validation
if ~isnumeric(A) || ~ismatrix(A) || isempty(A)
    error('Invalid input: A must be a non-empty numeric matrix.')
end

if ~isnumeric(b) || ~ismatrix(b) || isempty(b) || size(b,2) ~= 1
    error('Invalid input: b must be a non-empty numeric column vector.')
end

if size(A,1) ~= size(b,1)
    error('Invalid input: A and b must have the same number of rows.')
end

if any(~isfinite(A(:))) || any(~isfinite(b(:)))
    error('Invalid input: A and b must contain finite values only.')
end

% Rank calculations
rankA = rank(A);
rankAugmented = rank([A b]);

% Consistency check
if rankA == rankAugmented
    consistent = true;
    status = 'Consistent';
else
    consistent = false;
    status = 'Inconsistent';
end

% Store results
results.rankA = rankA;
results.rankAugmented = rankAugmented;
results.consistent = consistent;
results.status = status;

end
