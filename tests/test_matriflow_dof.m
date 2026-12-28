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
% Test 5: Negative number of unknowns

errorCaught = false;

try
    matriflow_dof(-1, 2);
catch ME
    errorCaught = true;
    assert(strcmp(ME.message, ...
        'Invalid input: Number of unknowns must be a non-negative integer.'));
end

assert(errorCaught, 'Test 5 failed: Expected error was not thrown.');

% Test 6: Negative number of equations

errorCaught = false;

try
    matriflow_dof(2, -1);
catch ME
    errorCaught = true;
    assert(strcmp(ME.message, ...
        'Invalid input: Number of equations must be a non-negative integer.'));
end

assert(errorCaught, 'Test 6 failed: Expected error was not thrown.');

% Test 7: Non-integer number of unknowns

errorCaught = false;

try
    matriflow_dof(2.5, 3);
catch ME
    errorCaught = true;
    assert(strcmp(ME.message, ...
        'Invalid input: Number of unknowns must be a non-negative integer.'));
end

assert(errorCaught, 'Test 7 failed: Expected error was not thrown.');

% Test 8: Non-integer number of equations

errorCaught = false;

try
    matriflow_dof(3, 2.5);
catch ME
    errorCaught = true;
    assert(strcmp(ME.message, ...
        'Invalid input: Number of equations must be a non-negative integer.'));
end

assert(errorCaught, 'Test 8 failed: Expected error was not thrown.');

% Test 9: Both inputs negative

errorCaught = false;

try
    matriflow_dof(-2, -3);
catch ME
    errorCaught = true;
    assert(strcmp(ME.message, ...
        'Invalid input: Number of unknowns must be a non-negative integer.'));
end

assert(errorCaught, 'Test 9 failed: Expected error was not thrown.');

% Test 10: Zero unknowns with positive equations

results = matriflow_dof(0, 3);
assert(results.DOF == -3);
assert(strcmp(results.status, 'Overdetermined'));

% Test 11: Positive unknowns with zero equations

results = matriflow_dof(4, 0);
assert(results.DOF == 4);
assert(strcmp(results.status, 'Underdetermined'));

% Test 12: One unknown and one equation

results = matriflow_dof(1, 1);
assert(results.DOF == 0);
assert(strcmp(results.status, 'Exactly specified'));

% Test 13: Large number of unknowns and equations

results = matriflow_dof(100, 80);
assert(results.DOF == 20);
assert(strcmp(results.status, 'Underdetermined'));

% Test 14: Equal large number of unknowns and equations

results = matriflow_dof(100, 100);
assert(results.DOF == 0);
assert(strcmp(results.status, 'Exactly specified'));

% Test 15: More equations than unknowns

results = matriflow_dof(10, 15);
assert(results.DOF == -5);
assert(strcmp(results.status, 'Overdetermined'));

disp('All MatriFlow DOF tests passed.');


disp('All MatriFlow DOF tests passed.');
