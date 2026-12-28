
function tests = test_matriflow_balance_check
tests = functiontests(localfunctions);
end

% Test 1: All balances close
function testAllBalancesClose(testCase)
r = matriflow_balance_check(100,100,[40;60],[40;60]);

verifyTrue(testCase,r.balanceVerified);
verifyEqual(testCase,r.totalResidual,0);
verifyEqual(testCase,r.componentResiduals,[0;0]);
end

% Test 2: Total balance fails
function testTotalBalanceFails(testCase)
r = matriflow_balance_check(100,90,[40;60],[40;60]);

verifyFalse(testCase,r.totalVerified);
verifyTrue(testCase,r.componentVerified);
verifyFalse(testCase,r.balanceVerified);
end

% Test 3: Component balance fails
function testComponentBalanceFails(testCase)
r = matriflow_balance_check(100,100,[40;60],[45;55]);

verifyTrue(testCase,r.totalVerified);
verifyFalse(testCase,r.componentVerified);
verifyFalse(testCase,r.balanceVerified);
end

% Test 4: Total and component balances fail
function testBothBalancesFail(testCase)
r = matriflow_balance_check(100,90,[40;60],[50;50]);

verifyFalse(testCase,r.totalVerified);
verifyFalse(testCase,r.componentVerified);
verifyEqual(testCase,r.status, ...
    'Total and component balances failed');
end

% Test 5: Small residual within tolerance
function testResidualWithinTolerance(testCase)
r = matriflow_balance_check(100,100+1e-9,[40;60],[40;60]);

verifyTrue(testCase,r.balanceVerified);
end

% Test 6: Residual outside tolerance
function testResidualOutsideTolerance(testCase)
r = matriflow_balance_check(100,100+1e-4,[40;60],[40;60]);

verifyFalse(testCase,r.totalVerified);
end

% Test 7: Zero flows
function testZeroFlows(testCase)
r = matriflow_balance_check(0,0,[0;0],[0;0]);

verifyTrue(testCase,r.balanceVerified);
verifyEqual(testCase,r.totalRelError,0);
verifyEqual(testCase,r.componentRelErrors,[0;0]);
end

% Test 8: Negative total inlet
function testNegativeTotalIn(testCase)
verifyError(testCase, ...
    @() matriflow_balance_check(-1,1,[1],[1]), ...
    'MatriFlow:InvalidTotalIn');
end

% Test 9: Negative component flow
function testNegativeComponent(testCase)
verifyError(testCase, ...
    @() matriflow_balance_check(10,10,[-1;11],[5;5]), ...
    'MatriFlow:InvalidComponentInValues');
end

% Test 10: Component vector length mismatch
function testComponentLengthMismatch(testCase)
verifyError(testCase, ...
    @() matriflow_balance_check(10,10,[5;5],[10]), ...
    'MatriFlow:ComponentDimensionMismatch');
end

% Test 11: Invalid absolute tolerance
function testInvalidAbsoluteTolerance(testCase)
verifyError(testCase, ...
    @() matriflow_balance_check(10,10,[5],[5],-1), ...
    'MatriFlow:InvalidAbsTol');
end

% Test 12: Non-finite component outlet
function testNonFiniteComponentOut(testCase)
verifyError(testCase, ...
    @() matriflow_balance_check(10,10,[5;5],[5;Inf]), ...
    'MatriFlow:InvalidComponentOutValues');
end
