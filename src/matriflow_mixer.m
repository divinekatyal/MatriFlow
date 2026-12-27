function results = matriflow_mixer(F1, F2, xA1, xA2)
% Input validation

% Input validation: Feed flow rates

if F1 < 0
    error('Invalid input F1: First feed flow rate cannot be negative.')
end

if F2 < 0
    error('Invalid input F2: Second feed flow rate cannot be negative.')
end

% Input validation: Mass fractions

if xA1 < 0 || xA1 > 1
    error('Invalid input xA1: First feed mass fraction must be between 0 and 1.')
end

if xA2 < 0 || xA2 > 1
    error('Invalid input xA2: Second feed mass fraction must be between 0 and 1.')
end
% Input validation: Total flow rate

if F1 + F2 == 0
    error('Invalid input: Both feed flow rates are zero. Total flow must be positive.')
end

% MatriFlow - Material Balance Solver
% Version 1.0
% Purpose: Solve a two-feed mixer material balance

% Total mass balance
F3 = F1 + F2;

% Component A balance
mA = F1*xA1 + F2*xA2;

% Component B balance
mB = F3 - mA;

% Outlet compositions
xA3 = mA/F3;
xB3 = mB/F3;

% Store results
results.totalFlow = F3;
results.componentA = mA;
results.componentB = mB;
results.xA = xA3;
results.xB = xB3;
% Balance verification

totalResidual = (F1 + F2) - F3;

componentAResidual = (F1*xA1 + F2*xA2) - mA;

componentBResidual = (F1*(1-xA1) + F2*(1-xA2)) - mB;

% Store verification results

results.totalResidual = totalResidual;
results.componentAResidual = componentAResidual;
results.componentBResidual = componentBResidual;

results.balanceVerified = ...
    abs(totalResidual) < 1e-10 && ...
    abs(componentAResidual) < 1e-10 && ...
    abs(componentBResidual) < 1e-10;
end
