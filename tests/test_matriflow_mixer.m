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

disp('All MatriFlow tests passed!');
