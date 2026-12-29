
% MatriFlow - Physical Feasibility Test Suite
% Feature 11

clc;
clear;

passed = 0;
failed = 0;

% Test 1: All positive variables
try
    r = matriflow_feasibility([5; 3; 2]);

    assert(r.feasible);
    assert(strcmp(r.status, 'Physically Feasible'));
    assert(r.violationCount == 0);

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 2: Zero variables are allowed
try
    r = matriflow_feasibility([5; 0; 2]);

    assert(r.feasible);
    assert(r.violationCount == 0);

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 3: Detect one negative variable
try
    r = matriflow_feasibility([5; -2; 3]);

    assert(~r.feasible);
    assert(r.violationCount == 1);
    assert(isequal(r.negativeIndices, 2));
    assert(r.negativeValues == -2);

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 4: Detect multiple negative variables
try
    r = matriflow_feasibility([-1; 2; -4]);

    assert(~r.feasible);
    assert(r.violationCount == 2);
    assert(isequal(r.negativeIndices, [1; 3]));

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 5: Custom variable names
try
    r = matriflow_feasibility( ...
        [2; -3], {'FeedFlow'; 'OutletFlow'});

    assert(strcmp(r.negativeVariables{1}, 'OutletFlow'));

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 6: Small negative value within tolerance
try
    r = matriflow_feasibility([-1e-12; 2], [], 1e-10);

    assert(r.feasible);
    assert(r.violationCount == 0);

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 7: Negative value outside tolerance
try
    r = matriflow_feasibility([-1e-5; 2], [], 1e-10);

    assert(~r.feasible);
    assert(r.violationCount == 1);

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 8: Empty solution must produce an error
try
    matriflow_feasibility([]);
    failed = failed + 1;
catch
    passed = passed + 1;
end

% Test 9: Invalid variable name count
try
    matriflow_feasibility([1; 2], {'Flow1'});
    failed = failed + 1;
catch
    passed = passed + 1;
end

% Test 10: Invalid tolerance
try
    matriflow_feasibility([1; 2], [], -1);
    failed = failed + 1;
catch
    passed = passed + 1;
end

% Display test summary
fprintf('MatriFlow Physical Feasibility Tests\n');
fprintf('Passed: %d\n', passed);
fprintf('Failed: %d\n', failed);

assert(failed == 0, 'Some tests failed.');
