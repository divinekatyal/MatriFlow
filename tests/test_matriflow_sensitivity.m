% MatriFlow - Sensitivity Analysis Test Suite
% Feature 15
% Total tests: 10

clc;
clear;

passed = 0;
failed = 0;

fprintf('\nMatriFlow Sensitivity Analysis Test Results\n');
fprintf('------------------------------------------\n');

% Test 1: Balanced baseline
try
    r = matriflow_sensitivity( ...
        [10 20], [10 20], {'A','B'}, 5, false);

    assert(r.base.balanceVerified);
    assert(r.base.totalResidual == 0);

    passed = passed + 1;
    fprintf('Test 1 passed: Balanced baseline\n');
catch
    failed = failed + 1;
    fprintf('Test 1 failed: Balanced baseline\n');
end

% Test 2: Perturbation changes total residual
try
    r = matriflow_sensitivity( ...
        [10 20], [10 20], {'A','B'}, 5, false);

    assert(isequal(r.changeTotalResidual, [5 5]));

    passed = passed + 1;
    fprintf('Test 2 passed: Total residual changes calculated\n');
catch
    failed = failed + 1;
    fprintf('Test 2 failed: Total residual changes calculation\n');
end

% Test 3: Only one inlet component changes per case
try
    r = matriflow_sensitivity( ...
        [10 20 30], [10 20 30], {'A','B','C'}, 5, false);

    assert(isequal(r.perturbedIn(:,1), [15;20;30]));
    assert(isequal(r.perturbedIn(:,2), [10;25;30]));
    assert(isequal(r.perturbedIn(:,3), [10;20;35]));

    passed = passed + 1;
    fprintf('Test 3 passed: Independent inlet perturbations\n');
catch
    failed = failed + 1;
    fprintf('Test 3 failed: Independent inlet perturbations\n');
end

% Test 4: Component residual changes
try
    r = matriflow_sensitivity( ...
        [10 20], [10 20], {'A','B'}, 5, false);

    assert(isequal(r.changeComponentResidual, [5 0;0 5]));

    passed = passed + 1;
    fprintf('Test 4 passed: Component residual changes\n');
catch
    failed = failed + 1;
    fprintf('Test 4 failed: Component residual changes\n');
end

% Test 5: Sensitivity coefficients
try
    r = matriflow_sensitivity( ...
        [10 20], [10 20], {'A','B'}, 5, false);

    assert(isequal(r.sensitivity, [1 1]));

    passed = passed + 1;
    fprintf('Test 5 passed: Sensitivity coefficients calculated\n');
catch
    failed = failed + 1;
    fprintf('Test 5 failed: Sensitivity coefficient calculation\n');
end

% Test 6: Dimension mismatch rejected
try
    expectError(@() matriflow_sensitivity( ...
        [10 20], [10], {'A','B'}, 5, false));

    passed = passed + 1;
    fprintf('Test 6 passed: Dimension mismatch rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 6 failed: Dimension mismatch rejection\n');
end

% Test 7: Negative flow rejected
try
    expectError(@() matriflow_sensitivity( ...
        [-1 20], [10 20], {'A','B'}, 5, false));

    passed = passed + 1;
    fprintf('Test 7 passed: Negative flow rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 7 failed: Negative flow rejection\n');
end

% Test 8: Invalid perturbation rejected
try
    expectError(@() matriflow_sensitivity( ...
        [10 20], [10 20], {'A','B'}, 0, false));

    passed = passed + 1;
    fprintf('Test 8 passed: Zero perturbation rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 8 failed: Zero perturbation rejection\n');
end

% Test 9: Component name mismatch rejected
try
    expectError(@() matriflow_sensitivity( ...
        [10 20], [10 20], {'A'}, 5, false));

    passed = passed + 1;
    fprintf('Test 9 passed: Component name mismatch rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 9 failed: Component name mismatch rejection\n');
end

% Test 10: Column vectors and output dimensions
try
    r = matriflow_sensitivity( ...
        [10;20], [10;20], {'A','B'}, 5, false);

    assert(isequal(size(r.perturbedIn), [2 2]));
    assert(isequal(size(r.perturbedResidual), [2 2]));
    assert(r.base.balanceVerified);
    assert(isempty(r.figureHandle));

    passed = passed + 1;
    fprintf('Test 10 passed: Column vectors and output dimensions\n');
catch
    failed = failed + 1;
    fprintf('Test 10 failed: Column vectors and output dimensions\n');
end

% Final report
fprintf('\n------------------------------------------\n');
fprintf('Passed: %d\n', passed);
fprintf('Failed: %d\n', failed);
fprintf('Total:  %d\n', passed + failed);

if failed == 0
    fprintf('All tests passed successfully.\n');
else
    fprintf('Some tests failed. Review the test cases.\n');
end

% Local helper
function expectError(testFunction)
    errorCaught = false;

    try
        testFunction();
    catch
        errorCaught = true;
    end

    assert(errorCaught, ...
        'Expected an error, but no error occurred.');
end
