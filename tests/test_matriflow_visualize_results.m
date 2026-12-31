% MatriFlow - Results Visualization Test Suite
% Feature 13
% Total tests: 10

clc;
clear;

passed = 0;
failed = 0;

fprintf('\nMatriFlow Results Visualization Test Results\n');
fprintf('------------------------------------------\n');

% Test 1: Correct component balances
try
    r = matriflow_visualize_results( ...
        [10 20], [10 20], {'A','B'}, false);

    assert(r.balanceVerified);
    assert(all(r.componentVerified));

    passed = passed + 1;
    fprintf('Test 1 passed: Correct component balances\n');
catch
    failed = failed + 1;
    fprintf('Test 1 failed: Correct component balances\n');
end

% Test 2: Imbalance detected
try
    r = matriflow_visualize_results( ...
        [10 20], [10 19], {'A','B'}, false);

    assert(~r.balanceVerified);
    assert(~r.componentVerified(2));

    passed = passed + 1;
    fprintf('Test 2 passed: Imbalance detected\n');
catch
    failed = failed + 1;
    fprintf('Test 2 failed: Imbalance detection\n');
end

% Test 3: Dimension mismatch
try
    expectError(@() matriflow_visualize_results( ...
        [10 20], [30], {'A','B'}, false));

    passed = passed + 1;
    fprintf('Test 3 passed: Dimension mismatch rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 3 failed: Dimension mismatch rejection\n');
end

% Test 4: Empty input rejected
try
    expectError(@() matriflow_visualize_results( ...
        [], [], {}, false));

    passed = passed + 1;
    fprintf('Test 4 passed: Empty inputs rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 4 failed: Empty input rejection\n');
end

% Test 5: Negative flow rejected
try
    expectError(@() matriflow_visualize_results( ...
        [-1 20], [10 20], {'A','B'}, false));

    passed = passed + 1;
    fprintf('Test 5 passed: Negative flow rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 5 failed: Negative flow rejection\n');
end

% Test 6: NaN rejected
try
    expectError(@() matriflow_visualize_results( ...
        [10 NaN], [10 20], {'A','B'}, false));

    passed = passed + 1;
    fprintf('Test 6 passed: NaN input rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 6 failed: NaN input rejection\n');
end

% Test 7: Component name count mismatch
try
    expectError(@() matriflow_visualize_results( ...
        [10 20], [10 20], {'A'}, false));

    passed = passed + 1;
    fprintf('Test 7 passed: Component name mismatch rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 7 failed: Component name mismatch rejection\n');
end

% Test 8: Invalid plot option rejected
try
    expectError(@() matriflow_visualize_results( ...
        [10 20], [10 20], {'A','B'}, 1));

    passed = passed + 1;
    fprintf('Test 8 passed: Invalid plot option rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 8 failed: Invalid plot option rejection\n');
end

% Test 9: Numerical results verified
try
    r = matriflow_visualize_results( ...
        [15 25], [15 25], {'A','B'}, false);

    assert(r.totalIn == 40);
    assert(r.totalOut == 40);
    assert(r.totalResidual == 0);
    assert(all(r.componentResidual == 0));
    assert(isempty(r.figureHandle));

    passed = passed + 1;
    fprintf('Test 9 passed: Numerical results verified\n');
catch
    failed = failed + 1;
    fprintf('Test 9 failed: Numerical results verification\n');
end

% Test 10: Column vector inputs
try
    r = matriflow_visualize_results( ...
        [10;20], [10;20], {'A','B'}, false);

    assert(r.balanceVerified);
    assert(isequal(size(r.componentIn), [2 1]));

    passed = passed + 1;
    fprintf('Test 10 passed: Column vector inputs supported\n');
catch
    failed = failed + 1;
    fprintf('Test 10 failed: Column vector input support\n');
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
