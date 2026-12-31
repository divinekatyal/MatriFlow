% MatriFlow - Scenario Analyzer Test Suite
% Feature 14
% Total tests: 10

clc;
clear;

passed = 0;
failed = 0;

fprintf('\nMatriFlow Scenario Analyzer Test Results\n');
fprintf('---------------------------------------\n');

% Test 1: Both cases balance correctly
try
    r = matriflow_scenario( ...
        [10 20], [10 20], ...
        [15 25], [15 25], ...
        {'A','B'}, false);

    assert(r.base.balanceVerified);
    assert(r.scenario.balanceVerified);

    passed = passed + 1;
    fprintf('Test 1 passed: Both cases balance\n');
catch
    failed = failed + 1;
    fprintf('Test 1 failed: Both cases balance\n');
end

% Test 2: Scenario imbalance detected
try
    r = matriflow_scenario( ...
        [10 20], [10 20], ...
        [15 25], [15 20], ...
        {'A','B'}, false);

    assert(r.base.balanceVerified);
    assert(~r.scenario.balanceVerified);

    passed = passed + 1;
    fprintf('Test 2 passed: Scenario imbalance detected\n');
catch
    failed = failed + 1;
    fprintf('Test 2 failed: Scenario imbalance detection\n');
end

% Test 3: Change in inlet values
try
    r = matriflow_scenario( ...
        [10 20], [10 20], ...
        [15 25], [15 25], ...
        {'A','B'}, false);

    assert(isequal(r.changeIn, [5;5]));

    passed = passed + 1;
    fprintf('Test 3 passed: Inlet changes calculated\n');
catch
    failed = failed + 1;
    fprintf('Test 3 failed: Inlet changes calculation\n');
end

% Test 4: Change in residuals
try
    r = matriflow_scenario( ...
        [10 20], [10 20], ...
        [15 25], [15 20], ...
        {'A','B'}, false);

    assert(isequal(r.changeResidual, [0;5]));

    passed = passed + 1;
    fprintf('Test 4 passed: Residual changes calculated\n');
catch
    failed = failed + 1;
    fprintf('Test 4 failed: Residual changes calculation\n');
end

% Test 5: Dimension mismatch rejected
try
    expectError(@() matriflow_scenario( ...
        [10 20], [10], [15 25], [15 25], ...
        {'A','B'}, false));

    passed = passed + 1;
    fprintf('Test 5 passed: Dimension mismatch rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 5 failed: Dimension mismatch rejection\n');
end

% Test 6: Negative flow rejected
try
    expectError(@() matriflow_scenario( ...
        [-1 20], [10 20], [15 25], [15 25], ...
        {'A','B'}, false));

    passed = passed + 1;
    fprintf('Test 6 passed: Negative flow rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 6 failed: Negative flow rejection\n');
end

% Test 7: NaN flow rejected
try
    expectError(@() matriflow_scenario( ...
        [10 NaN], [10 20], [15 25], [15 25], ...
        {'A','B'}, false));

    passed = passed + 1;
    fprintf('Test 7 passed: NaN flow rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 7 failed: NaN flow rejection\n');
end

% Test 8: Component name mismatch rejected
try
    expectError(@() matriflow_scenario( ...
        [10 20], [10 20], [15 25], [15 25], ...
        {'A'}, false));

    passed = passed + 1;
    fprintf('Test 8 passed: Component name mismatch rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 8 failed: Component name mismatch rejection\n');
end

% Test 9: Invalid plot option rejected
try
    expectError(@() matriflow_scenario( ...
        [10 20], [10 20], [15 25], [15 25], ...
        {'A','B'}, 1));

    passed = passed + 1;
    fprintf('Test 9 passed: Invalid plot option rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 9 failed: Invalid plot option rejection\n');
end

% Test 10: Column vectors and numerical outputs
try
    r = matriflow_scenario( ...
        [10;20], [10;20], ...
        [12;22], [12;22], ...
        {'A','B'}, false);

    assert(r.base.totalIn == 30);
    assert(r.scenario.totalIn == 34);
    assert(r.scenario.totalOut == 34);
    assert(r.scenario.totalResidual == 0);
    assert(r.scenario.balanceVerified);
    assert(isempty(r.figureHandle));

    passed = passed + 1;
    fprintf('Test 10 passed: Column vectors and results verified\n');
catch
    failed = failed + 1;
    fprintf('Test 10 failed: Column vectors and results verification\n');
end

% Final report
fprintf('\n---------------------------------------\n');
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
