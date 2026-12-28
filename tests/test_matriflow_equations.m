% MatriFlow - Equation Generator Test Suite
% Feature 8

clc;
clear;

passed = 0;
failed = 0;

% Test 1: Basic total balance
try
    r = matriflow_equations({'F1','F2'}, {'A','B'}, 'F3');

    assert(strcmp(r.totalEquation, ...
        'F_F3 = F_F1 + F_F2'));

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 2: Component A equation
try
    r = matriflow_equations({'F1','F2'}, {'A','B'}, 'F3');

    assert(strcmp(r.componentEquations{1}, ...
        'F_F3*x_A_F3 = F_F1*x_A_F1 + F_F2*x_A_F2'));

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 3: Component B equation
try
    r = matriflow_equations({'F1','F2'}, {'A','B'}, 'F3');

    assert(strcmp(r.componentEquations{2}, ...
        'F_F3*x_B_F3 = F_F1*x_B_F1 + F_F2*x_B_F2'));

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 4: Single feed
try
    r = matriflow_equations({'F1'}, {'A'}, 'F2');

    assert(strcmp(r.totalEquation, 'F_F2 = F_F1'));

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 5: Three feeds
try
    r = matriflow_equations({'F1','F2','F3'}, {'A'}, 'F4');

    assert(strcmp(r.totalEquation, ...
        'F_F4 = F_F1 + F_F2 + F_F3'));

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 6: Equation count
try
    r = matriflow_equations({'F1','F2'}, {'A','B','C'}, 'F3');

    assert(r.equationCount == 4);

    passed = passed + 1;
catch
    failed = failed + 1;
end

% Test 7: Empty feeds must produce an error
try
    matriflow_equations({}, {'A'}, 'F2');
    failed = failed + 1;
catch
    passed = passed + 1;
end

% Test 8: Empty components must produce an error
try
    matriflow_equations({'F1'}, {}, 'F2');
    failed = failed + 1;
catch
    passed = passed + 1;
end

% Test 9: Invalid outlet name must produce an error
try
    matriflow_equations({'F1'}, {'A'}, '2F');
    failed = failed + 1;
catch
    passed = passed + 1;
end

% Test 10: Duplicate stream names must produce an error
try
    matriflow_equations({'F1','F1'}, {'A'}, 'F2');
    failed = failed + 1;
catch
    passed = passed + 1;
end

% Display test summary
fprintf('MatriFlow Equation Generator Tests\n');
fprintf('Passed: %d\n', passed);
fprintf('Failed: %d\n', failed);

assert(failed == 0, 'Some tests failed.');
