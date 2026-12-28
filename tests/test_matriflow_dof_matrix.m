% MatriFlow - Matrix DOF Analyzer Test Suite
% Version 2.0

% Test 1: Independent equations
A = [1 0; 0 1];
results = matriflow_dof_matrix(A);
assert(results.independentEquations == 2);
assert(results.DOF == 0);
assert(strcmp(results.status, 'Exactly specified'));

% Test 2: Dependent equations
A = [1 1; 2 2];
results = matriflow_dof_matrix(A);
assert(results.independentEquations == 1);
assert(results.DOF == 1);
assert(strcmp(results.status, 'Underdetermined'));

% Test 3: Underdetermined system
A = [1 2 3; 4 5 6];
results = matriflow_dof_matrix(A);
assert(results.independentEquations == 2);
assert(results.DOF == 1);
assert(strcmp(results.status, 'Underdetermined'));

% Test 4: More equations than unknowns
A = [1 0; 0 1; 1 1];
results = matriflow_dof_matrix(A);
assert(results.independentEquations == 2);
assert(results.DOF == 0);
assert(strcmp(results.status, 'Exactly specified'));

% Test 5: Zero matrix
A = zeros(2,3);
results = matriflow_dof_matrix(A);
assert(results.independentEquations == 0);
assert(results.DOF == 3);
assert(strcmp(results.status, 'Underdetermined'));

disp('All MatriFlow matrix DOF tests passed.');
