% MatriFlow - Automated Testing
% Test 1: Standard mixer problem

results = matriflow_mixer(100, 200, 0.20, 0.50);

% Check total flow
assert(results.totalFlow == 300);

% Check component A
assert(results.componentA == 120);

% Check component B
assert(results.componentB == 180);

% Check outlet composition
assert(abs(results.xA - 0.40) < 1e-10);

assert(abs(results.xB - 0.60) < 1e-10);

% Check balance verification
assert(results.balanceVerified == true);
% Test 2: Equal feed rates

results2 = matriflow_mixer(100, 100, 0.10, 0.30);

assert(results2.totalFlow == 200);

assert(abs(results2.xA - 0.20) < 1e-10);

assert(results2.balanceVerified == true);
% Test 3: Pure component feeds

results3 = matriflow_mixer(100, 100, 0, 1);

assert(results3.totalFlow == 200);

assert(results3.componentA == 100);

assert(results3.componentB == 100);

assert(results3.xA == 0.50);

assert(results3.balanceVerified == true);
% Test 4: One feed contains no component A

results4 = matriflow_mixer(150, 50, 0.40, 0);

assert(results4.totalFlow == 200);
assert(abs(results4.xA - 0.30) < 1e-10);
assert(abs(results4.xB - 0.70) < 1e-10);
assert(results4.balanceVerified == true);
% Test 5: Unequal feed rates

results5 = matriflow_mixer(300, 100, 0.60, 0.20);

assert(results5.totalFlow == 400);

assert(results5.componentA == 200);

assert(results5.componentB == 200);

assert(abs(results5.xA - 0.50) < 1e-10);

assert(abs(results5.xB - 0.50) < 1e-10);

assert(results5.balanceVerified == true);
% Test 6: Negative feed flow rate

errorCaught = false;

try
    matriflow_mixer(-100, 200, 0.20, 0.50);
catch
    errorCaught = true;
end

assert(errorCaught == true);
% Test 7: Invalid mass fraction

errorCaught = false;

try
    matriflow_mixer(100, 200, 1.2, 0.50);
catch
    errorCaught = true;
end

assert(errorCaught == true);
% Test 8: Zero total feed flow

errorCaught = false;

try
    matriflow_mixer(0, 0, 0.20, 0.50);
catch
    errorCaught = true;
end

assert(errorCaught == true);
% Test 9: Negative mass fraction

errorCaught = false;

try
    matriflow_mixer(100, 200, -0.2, 0.50);
catch
    errorCaught = true;
end

assert(errorCaught == true);
% Test 10: Invalid mass fraction in second feed

errorCaught = false;

try
    matriflow_mixer(100, 200, 0.20, 1.5);
catch
    errorCaught = true;
end

assert(errorCaught == true);
% Test 11: Zero flow in first feed

results11 = matriflow_mixer(0, 200, 0.20, 0.50);

assert(results11.totalFlow == 200);

assert(abs(results11.xA - 0.50) < 1e-10);

assert(abs(results11.xB - 0.50) < 1e-10);

assert(results11.balanceVerified == true);
% Test 12: Zero flow in second feed

results12 = matriflow_mixer(200, 0, 0.40, 0.50);

assert(results12.totalFlow == 200);

assert(abs(results12.xA - 0.40) < 1e-10);

assert(abs(results12.xB - 0.60) < 1e-10);

assert(results12.balanceVerified == true);
% Test 13: Both feeds contain pure component A

results13 = matriflow_mixer(100, 200, 1, 1);

assert(results13.totalFlow == 300);

assert(results13.componentA == 300);

assert(results13.componentB == 0);

assert(results13.xA == 1);

assert(results13.xB == 0);

assert(results13.balanceVerified == true);
% Test 14: Both feeds contain pure component B

results14 = matriflow_mixer(100, 200, 0, 0);

assert(results14.totalFlow == 300);

assert(results14.componentA == 0);

assert(results14.componentB == 300);

assert(results14.xA == 0);

assert(results14.xB == 1);

assert(results14.balanceVerified == true);
% Test 15: Very small but valid feed flow rates

results15 = matriflow_mixer(0.001, 0.002, 0.20, 0.50);

assert(abs(results15.totalFlow - 0.003) < 1e-10);

assert(abs(results15.componentA - 0.0012) < 1e-10);

assert(abs(results15.componentB - 0.0018) < 1e-10);

assert(abs(results15.xA - 0.40) < 1e-10);

assert(abs(results15.xB - 0.60) < 1e-10);

assert(results15.balanceVerified == true);
% Test 16: Verify exact negative-flow diagnostic

errorCaught = false;

try
    matriflow_mixer(-100, 200, 0.20, 0.50);
catch ME
    errorCaught = true;
    assert(strcmp(ME.message, ...
        'Invalid input F1: First feed flow rate cannot be negative.'));
end

assert(errorCaught, 'Test 16 failed: Expected error was not thrown.');
% Test 17: Verify exact second-feed negative-flow diagnostic

errorCaught = false;

try
    matriflow_mixer(100, -200, 0.20, 0.50);
catch ME
    errorCaught = true;
    assert(strcmp(ME.message, ...
        'Invalid input F2: Second feed flow rate cannot be negative.'));
end

assert(errorCaught, 'Test 17 failed: Expected error was not thrown.');
% Test 18: Verify exact first-feed mass-fraction diagnostic

errorCaught = false;

try
    matriflow_mixer(100, 200, 1.2, 0.50);
catch ME
    errorCaught = true;
    assert(strcmp(ME.message, ...
        'Invalid input xA1: First feed mass fraction must be between 0 and 1.'));
end

assert(errorCaught, 'Test 18 failed: Expected error was not thrown.');
% Test 19: Verify exact second-feed mass-fraction diagnostic

errorCaught = false;

try
    matriflow_mixer(100, 200, 0.20, 1.5);
catch ME
    errorCaught = true;
    assert(strcmp(ME.message, ...
        'Invalid input xA2: Second feed mass fraction must be between 0 and 1.'));
end

assert(errorCaught, 'Test 19 failed: Expected error was not thrown.');
% Test 20: Verify exact zero-total-flow diagnostic

errorCaught = false;

try
    matriflow_mixer(0, 0, 0.20, 0.50);
catch ME
    errorCaught = true;
    assert(strcmp(ME.message, ...
        'Invalid input: Both feed flow rates are zero. Total flow must be positive.'));
end

assert(errorCaught, 'Test 20 failed: Expected error was not thrown.');
disp('All MatriFlow tests passed!');
