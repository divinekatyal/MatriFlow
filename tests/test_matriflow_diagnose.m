
% MatriFlow - Intelligent Error Diagnosis Test Suite
% Feature 10

clc;
clear;

passed = 0;
failed = 0;

% Test 1: Unique solution diagnosis
try
    r = matriflow_diagnose([1 1; 1 -1], [10; 2]);

    assert(strcmp(r.status, 'Unique Solution'));
    assert(r.consistent);
    assert(r.solutionUnique);
    assert(r.dof == 0);

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 2: Underdetermined diagnosis
try
    r = matriflow_diagnose([1 1], 5);

    assert(strcmp(r.status, 'Underdetermined System'));
    assert(r.consistent);
    assert(~r.solutionUnique);
    assert(r.dof == 1);

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 3: Inconsistent system diagnosis
try
    r = matriflow_diagnose([1 1; 1 1], [2; 3]);

    assert(strcmp(r.status, 'Inconsistent System'));
    assert(~r.consistent);
    assert(~r.solutionUnique);

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 4: Detect zero coefficient rows
try
    r = matriflow_diagnose([1 0; 0 0], [3; 0]);

    assert(r.zeroRows == 1);
    assert(isequal(r.zeroRowIndices, 2));

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 5: Zero row with contradiction
try
    r = matriflow_diagnose([1 0; 0 0], [3; 4]);

    assert(~r.consistent);
    assert(strcmp(r.status, 'Inconsistent System'));
    assert(r.zeroRows == 1);

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 6: Verify diagnostic text exists
try
    r = matriflow_diagnose([1 1], 5);

    assert(ischar(r.diagnosis));
    assert(~isempty(r.diagnosis));
    assert(ischar(r.recommendation));
    assert(~isempty(r.recommendation));

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 7: Verify report fields
try
    r = matriflow_diagnose(eye(2), [3; 7]);

    assert(isfield(r, 'report'));
    assert(r.report.equationCount == 2);
    assert(r.report.unknownCount == 2);
    assert(r.report.independentEquationCount == 2);
    assert(r.report.degreesOfFreedom == 0);

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 8: Dimension mismatch
try
    matriflow_diagnose(eye(2), [1; 2; 3]);
    failed = failed + 1;
catch
    passed = passed + 1;
end

% Test 9: Invalid matrix
try
    matriflow_diagnose([1 NaN; 0 1], [1; 2]);
    failed = failed + 1;
catch
    passed = passed + 1;
end

% Test 10: Invalid right-hand-side vector
try
    matriflow_diagnose(eye(2), [1 2; 3 4]);
    failed = failed + 1;
catch
    passed = passed + 1;
end

% Display test summary
fprintf('MatriFlow Intelligent Error Diagnosis Tests\n');
fprintf('Passed: %d\n', passed);
fprintf('Failed: %d\n', failed);

assert(failed == 0, 'Some tests failed.');
