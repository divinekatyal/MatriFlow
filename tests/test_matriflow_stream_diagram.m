
% MatriFlow - Stream Diagram Test Suite
% Feature 12
% Total tests: 10

clc;
clear;

passed = 0;
failed = 0;

fprintf('\nMatriFlow Stream Diagram Test Results\n');
fprintf('------------------------------------\n');

% Test 1: Valid material balance
try
    r = matriflow_stream_diagram(10, 20, 30, false);
    assert(r.balanceVerified);
    passed = passed + 1;
    fprintf('Test 1 passed: Valid material balance\n');
catch
    failed = failed + 1;
    fprintf('Test 1 failed: Valid material balance\n');
end

% Test 2: Zero feed
try
    r = matriflow_stream_diagram(0, 20, 20, false);
    assert(r.balanceVerified);
    passed = passed + 1;
    fprintf('Test 2 passed: Zero feed\n');
catch
    failed = failed + 1;
    fprintf('Test 2 failed: Zero feed\n');
end

% Test 3: All flow rates zero
try
    r = matriflow_stream_diagram(0, 0, 0, false);
    assert(r.balanceVerified);
    passed = passed + 1;
    fprintf('Test 3 passed: All zero flow rates\n');
catch
    failed = failed + 1;
    fprintf('Test 3 failed: All zero flow rates\n');
end

% Test 4: Incorrect material balance
try
    r = matriflow_stream_diagram(10, 20, 25, false);
    assert(~r.balanceVerified);
    assert(strcmp(r.status, 'Material balance not verified'));
    passed = passed + 1;
    fprintf('Test 4 passed: Incorrect material balance detected\n');
catch
    failed = failed + 1;
    fprintf('Test 4 failed: Incorrect material balance detection\n');
end

% Test 5: Negative flow rate must raise an error
try
    expectError(@() matriflow_stream_diagram(-1, 10, 9, false));
    passed = passed + 1;
    fprintf('Test 5 passed: Negative flow rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 5 failed: Negative flow rejection\n');
end

% Test 6: Infinite flow rate must raise an error
try
    expectError(@() matriflow_stream_diagram(Inf, 10, Inf, false));
    passed = passed + 1;
    fprintf('Test 6 passed: Infinite flow rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 6 failed: Infinite flow rejection\n');
end

% Test 7: Invalid plot option must raise an error
try
    expectError(@() matriflow_stream_diagram(10, 20, 30, 1));
    passed = passed + 1;
    fprintf('Test 7 passed: Invalid plot option rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 7 failed: Invalid plot option rejection\n');
end

% Test 8: Output values are correct
try
    r = matriflow_stream_diagram(12, 18, 30, false);

    assert(r.feed1 == 12);
    assert(r.feed2 == 18);
    assert(r.outlet == 30);
    assert(r.expectedOutlet == 30);
    assert(r.residual == 0);

    passed = passed + 1;
    fprintf('Test 8 passed: Output values verified\n');
catch
    failed = failed + 1;
    fprintf('Test 8 failed: Output values verification\n');
end

% Test 9: Figure handle remains empty when plotting is disabled
try
    r = matriflow_stream_diagram(10, 15, 25, false);
    assert(isempty(r.figureHandle));

    passed = passed + 1;
    fprintf('Test 9 passed: Plot disabled correctly\n');
catch
    failed = failed + 1;
    fprintf('Test 9 failed: Plot disabled correctly\n');
end

% Test 10: Vector input must raise an error
try
    expectError(@() matriflow_stream_diagram([10 20], 5, 25, false));

    passed = passed + 1;
    fprintf('Test 10 passed: Vector flow input rejected\n');
catch
    failed = failed + 1;
    fprintf('Test 10 failed: Vector flow input rejection\n');
end

% Final report
fprintf('\n------------------------------------\n');
fprintf('Passed: %d\n', passed);
fprintf('Failed: %d\n', failed);
fprintf('Total:  %d\n', passed + failed);

if failed == 0
    fprintf('All tests passed successfully.\n');
else
    fprintf('Some tests failed. Review the test cases.\n');
end

% Local helper function
function expectError(testFunction)
    errorCaught = false;

    try
        testFunction();
    catch
        errorCaught = true;
    end

    assert(errorCaught, 'Expected an error, but no error occurred.');
end
