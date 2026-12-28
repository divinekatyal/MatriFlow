function results = matriflow_balance_check(totalIn, totalOut, ...
    componentIn, componentOut, absTol, relTol)

% MatriFlow - Material Balance Residual & Verification Analyzer
% Version 1.0
% Purpose:
% Independently verify total and component material balances
% using absolute and relative tolerances.

% Default tolerances
if nargin < 5
    absTol = 1e-10;
end

if nargin < 6
    relTol = 1e-8;
end

% Validate total inlet flow
if ~isnumeric(totalIn) || ~isscalar(totalIn) || ...
        ~isreal(totalIn) || ~isfinite(totalIn) || totalIn < 0
    error('MatriFlow:InvalidTotalIn', ...
        'Total inlet flow must be a finite non-negative real scalar.')
end

% Validate total outlet flow
if ~isnumeric(totalOut) || ~isscalar(totalOut) || ...
        ~isreal(totalOut) || ~isfinite(totalOut) || totalOut < 0
    error('MatriFlow:InvalidTotalOut', ...
        'Total outlet flow must be a finite non-negative real scalar.')
end

% Validate component inlet flows
if ~isnumeric(componentIn) || ~isvector(componentIn) || ...
        isempty(componentIn) || ~isreal(componentIn)
    error('MatriFlow:InvalidComponentIn', ...
        'Component inlet flows must be a non-empty real numeric vector.')
end

if any(~isfinite(componentIn(:))) || any(componentIn(:) < 0)
    error('MatriFlow:InvalidComponentInValues', ...
        'Component inlet flows must be finite and non-negative.')
end

% Validate component outlet flows
if ~isnumeric(componentOut) || ~isvector(componentOut) || ...
        isempty(componentOut) || ~isreal(componentOut)
    error('MatriFlow:InvalidComponentOut', ...
        'Component outlet flows must be a non-empty real numeric vector.')
end

if any(~isfinite(componentOut(:))) || any(componentOut(:) < 0)
    error('MatriFlow:InvalidComponentOutValues', ...
        'Component outlet flows must be finite and non-negative.')
end

% Validate component vector dimensions
if numel(componentIn) ~= numel(componentOut)
    error('MatriFlow:ComponentDimensionMismatch', ...
        'Inlet and outlet component vectors must have equal lengths.')
end

% Validate absolute tolerance
if ~isnumeric(absTol) || ~isscalar(absTol) || ...
        ~isreal(absTol) || ~isfinite(absTol) || absTol < 0
    error('MatriFlow:InvalidAbsTol', ...
        'Absolute tolerance must be a finite non-negative scalar.')
end

% Validate relative tolerance
if ~isnumeric(relTol) || ~isscalar(relTol) || ...
        ~isreal(relTol) || ~isfinite(relTol) || relTol < 0
    error('MatriFlow:InvalidRelTol', ...
        'Relative tolerance must be a finite non-negative scalar.')
end

% Total balance residual: inlet minus outlet
totalResidual = totalIn - totalOut;

totalAbsError = abs(totalResidual);

totalScale = max(abs(totalIn), abs(totalOut));

if totalScale == 0
    totalRelError = 0;
else
    totalRelError = totalAbsError / totalScale;
end

% Component balance residuals
componentIn = componentIn(:);
componentOut = componentOut(:);

componentResiduals = componentIn - componentOut;

componentAbsErrors = abs(componentResiduals);

componentScales = max(abs(componentIn), abs(componentOut));

componentRelErrors = zeros(size(componentScales));

nonzeroComponents = componentScales > 0;

componentRelErrors(nonzeroComponents) = ...
    componentAbsErrors(nonzeroComponents) ./ ...
    componentScales(nonzeroComponents);

% Tolerance checks
totalVerified = totalAbsError <= ...
    absTol + relTol * totalScale;

componentVerified = all(componentAbsErrors <= ...
    absTol + relTol * componentScales);

balanceVerified = totalVerified && componentVerified;

% Diagnostic status
if balanceVerified
    status = 'Balances verified';
elseif ~totalVerified && ~componentVerified
    status = 'Total and component balances failed';
elseif ~totalVerified
    status = 'Total balance failed';
else
    status = 'Component balance failed';
end

% Store results
results.totalIn = totalIn;
results.totalOut = totalOut;
results.totalResidual = totalResidual;
results.totalAbsError = totalAbsError;
results.totalRelError = totalRelError;
results.totalVerified = totalVerified;

results.componentIn = componentIn;
results.componentOut = componentOut;
results.componentResiduals = componentResiduals;
results.componentAbsErrors = componentAbsErrors;
results.componentRelErrors = componentRelErrors;
results.componentVerified = componentVerified;

results.absTol = absTol;
results.relTol = relTol;
results.balanceVerified = balanceVerified;
results.status = status;

end
