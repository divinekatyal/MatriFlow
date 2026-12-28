% MatriFlow - DOF Analyzer Test Suite
% Version 1.0

% Test 1: Exactly specified
results = matriflow_dof(3, 3);
assert(results.DOF == 0);
assert(strcmp(results.status, 'Exactly specified'));

% Test 2: Underdetermined
results = matriflow_dof(4, 2);
assert(results.DOF == 2);
assert(strcmp(results.status, 'Underdetermined'));

% Test 3: Overdetermined
results = matriflow_dof(2, 4);
assert(results.DOF == -2);
assert(strcmp(results.status, 'Overdetermined'));

% Test 4: No unknowns and no equations
results = matriflow_dof(0, 0);
assert(results.DOF == 0);
assert(strcmp(results.status, 'Exactly specified'));

disp('All MatriFlow DOF tests passed.');
