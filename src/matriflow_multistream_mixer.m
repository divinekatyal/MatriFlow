function results = matriflow_multistream_mixer(flowRates, compositions)

% MatriFlow - General Multistream, Multicomponent Mixer
% Version 1.0
% Purpose:
% Calculate total flow, component flow rates, and outlet
% composition for an arbitrary number of feed streams
% and components.

% Input validation: Flow rates
if ~isnumeric(flowRates) || ~ismatrix(flowRates) || ...
        isempty(flowRates) || size(flowRates,2) ~= 1 || ...
        ~isreal(flowRates)
    error('MatriFlow:InvalidFlowRates', ...
        'Flow rates must be a non-empty real numeric column vector.')
end

if any(~isfinite(flowRates(:)))
    error('MatriFlow:NonFiniteFlowRates', ...
        'Flow rates must contain finite values only.')
end

if any(flowRates < 0)
    error('MatriFlow:NegativeFlowRates', ...
        'Flow rates cannot be negative.')
end

% Input validation: Compositions
if ~isnumeric(compositions) || ~ismatrix(compositions) || ...
        isempty(compositions) || ~isreal(compositions)
    error('MatriFlow:InvalidCompositions', ...
        'Compositions must be a non-empty real numeric matrix.')
end

if any(~isfinite(compositions(:)))
    error('MatriFlow:NonFiniteCompositions', ...
        'Compositions must contain finite values only.')
end

% Dimension validation
if size(compositions,1) ~= length(flowRates)
    error('MatriFlow:DimensionMismatch', ...
        'Each feed stream must have one composition row.')
end

% Composition validation
if any(compositions(:) < 0) || any(compositions(:) > 1)
    error('MatriFlow:InvalidCompositionFractions', ...
        'Composition fractions must be between 0 and 1.')
end

% Every feed composition must sum to 1
rowSums = sum(compositions,2);

if any(abs(rowSums - 1) > 1e-10)
    error('MatriFlow:CompositionSumError', ...
        'Each feed composition row must sum to 1.')
end

% Total flow validation
totalFlow = sum(flowRates);

if totalFlow <= 0
    error('MatriFlow:ZeroTotalFlow', ...
        'Total feed flow must be positive.')
end

% Component flow rates in each feed
feedComponentFlows = flowRates .* compositions;

% Total component flow rates at outlet
componentFlows = sum(feedComponentFlows,1);

% Outlet composition
outletComposition = componentFlows / totalFlow;

% Verify total material balance
totalResidual = sum(flowRates) - totalFlow;

% Verify component balances
componentResiduals = componentFlows - sum(feedComponentFlows,1);

% Store results
results.numFeeds = length(flowRates);
results.numComponents = size(compositions,2);
results.totalFlow = totalFlow;
results.feedComponentFlows = feedComponentFlows;
results.componentFlows = componentFlows;
results.outletComposition = outletComposition;
results.totalResidual = totalResidual;
results.componentResiduals = componentResiduals;

results.balanceVerified = ...
    abs(totalResidual) < 1e-10 && ...
    all(abs(componentResiduals) < 1e-10);

end
