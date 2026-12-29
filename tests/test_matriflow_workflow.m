
% MatriFlow - Integrated Workflow Test Suite
% Feature 9

clc;
clear;

passed = 0;
failed = 0;

% Test 1: Unique solution
try
    A = [1 1; 1 -1];
    b = [10; 2];

    r = matriflow_workflow(A, b);

    assert(strcmp(r.status, 'Unique Solution'));
    assert(r.consistent);
    assert(r.dof == 0);
    assert(norm(r.solution - [6; 4]) < 1e-10);

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 2: Underdetermined system
try
    A = [1 1];
    b = 5;

    r = matriflow_workflow(A, b);

    assert(strcmp(r.status, 'Underdetermined System'));
    assert(r.consistent);
    assert(r.dof == 1);
    assert(r.balanceVerified);

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 3: Inconsistent system
try
    A = [1 1; 1 1];
    b = [2; 3];

    r = matriflow_workflow(A, b);

    assert(strcmp(r.status, 'Inconsistent System'));
    assert(~r.consistent);
    assert(isempty(r.solution));

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 4: Zero right-hand side
try
    A = eye(2);
    b = [0; 0];

    r = matriflow_workflow(A, b);

    assert(strcmp(r.status, 'Unique Solution'));
    assert(norm(r.solution) < 1e-10);
    assert(r.balanceVerified);

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 5: Residual verification
try
    A = [2 0; 0 3];
    b = [8; 9];

    r = matriflow_workflow(A, b);

    assert(r.residualNorm < 1e-10);
    assert(r.balanceVerified);

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 6: Dimension mismatch
try
    matriflow_workflow(eye(2), [1; 2; 3]);
    failed = failed + 1;
catch
    passed = passed + 1;
end

% Test 7: Invalid empty matrix
try
    matriflow_workflow([], [1; 2]);
    failed = failed + 1;
catch
    passed = passed + 1;
end

% Test 8: Invalid nonfinite matrix
try
    A = [1 NaN; 0 1];
    matriflow_workflow(A, [1; 2]);
    failed = failed + 1;
catch
    passed = passed + 1;
end

% Test 9: Invalid vector shape
try
    matriflow_workflow(eye(2), [1 2; 3 4]);
    failed = failed + 1;
catch
    passed = passed + 1;
end

% Test 10: Report fields
try
    r = matriflow_workflow(eye(2), [3; 7]);

    assert(isfield(r, 'report'));
    assert(r.report.equationCount == 2);
    assert(r.report.unknownCount == 2);
    assert(r.report.independentEquationCount == 2);
    assert(r.report.degreesOfFreedom == 0);

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Display test summary
fprintf('MatriFlow Integrated Workflow Tests\n');
fprintf('Passed: %d\n', passed);
fprintf('Failed: %d\n', failed);

assert(failed == 0, 'Some tests failed.');
