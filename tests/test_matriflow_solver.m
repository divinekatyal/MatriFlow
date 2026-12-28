function tests = test_matriflow_solver
tests = functiontests(localfunctions);
end

% Test 1: Unique solution
function testUniqueSolution(testCase)
A = [2 1; 1 3];
b = [5; 7];

r = matriflow_solver(A,b);

verifyEqual(testCase,r.solution,[1.6;1.8],'AbsTol',1e-10);
verifyEqual(testCase,r.status,'Unique solution');
end

% Test 2: Single unknown
function testSingleUnknown(testCase)
A = 2;
b = 8;

r = matriflow_solver(A,b);

verifyEqual(testCase,r.solution,4,'AbsTol',1e-10);
end

% Test 3: Underdetermined system
function testUnderdetermined(testCase)
A = [1 1];
b = 4;

r = matriflow_solver(A,b);

verifyEqual(testCase,r.status,'Infinitely many solutions');
verifyEqual(testCase,r.DOF,1);
verifyEqual(testCase,A*r.solution,b,'AbsTol',1e-10);
end

% Test 4: Inconsistent system
function testInconsistent(testCase)
A = [1 1; 2 2];
b = [3; 7];

r = matriflow_solver(A,b);

verifyEqual(testCase,r.status,'Inconsistent');
verifyEmpty(testCase,r.solution);
verifyTrue(testCase,isnan(r.residualNorm));
end

% Test 5: Residual verification
function testResidual(testCase)
A = [1 2; 3 4];
b = [5; 11];

r = matriflow_solver(A,b);

verifyLessThanOrEqual(testCase,r.residualNorm,1e-10);
end

% Test 6: Zero right-hand side
function testZeroRHS(testCase)
A = [1 2; 3 4];
b = [0; 0];

r = matriflow_solver(A,b);

verifyEqual(testCase,r.solution,[0;0],'AbsTol',1e-10);
end

% Test 7: Empty matrix
function testEmptyA(testCase)
verifyError(testCase, ...
    @() matriflow_solver([],1), ...
    'MatriFlow:InvalidA');
end

% Test 8: Non-numeric matrix
function testNonNumericA(testCase)
verifyError(testCase, ...
    @() matriflow_solver('abc',1), ...
    'MatriFlow:InvalidA');
end

% Test 9: Non-finite matrix
function testNonFiniteA(testCase)
verifyError(testCase, ...
    @() matriflow_solver([1 Inf],1), ...
    'MatriFlow:NonFiniteA');
end

% Test 10: Dimension mismatch
function testDimensionMismatch(testCase)
verifyError(testCase, ...
    @() matriflow_solver([1 2;3 4],[1;2;3]), ...
    'MatriFlow:DimensionMismatch');
end

% Test 11: Invalid RHS shape
function testInvalidBShape(testCase)
verifyError(testCase, ...
    @() matriflow_solver([1 2;3 4],[1 2]), ...
    'MatriFlow:InvalidB');
end

% Test 12: Non-finite RHS
function testNonFiniteB(testCase)
verifyError(testCase, ...
    @() matriflow_solver([1 2],Inf), ...
    'MatriFlow:NonFiniteB');
end
