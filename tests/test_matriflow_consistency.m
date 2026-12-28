function tests = test_matriflow_consistency
tests = functiontests(localfunctions);
end

% Test 1: Consistent independent equations
function testIndependentEquations(testCase)
A = [1 1; 1 -1];
b = [4; 2];
results = matriflow_consistency(A, b);
verifyTrue(testCase, results.consistent);
end

% Test 2: Consistent dependent equations
function testDependentEquations(testCase)
A = [1 1; 2 2];
b = [3; 6];
results = matriflow_consistency(A, b);
verifyTrue(testCase, results.consistent);
end

% Test 3: Inconsistent equations
function testInconsistentEquations(testCase)
A = [1 1; 2 2];
b = [3; 7];
results = matriflow_consistency(A, b);
verifyFalse(testCase, results.consistent);
end

% Test 4: Underdetermined system
function testUnderdeterminedSystem(testCase)
A = [1 1 1];
b = 5;
results = matriflow_consistency(A, b);
verifyTrue(testCase, results.consistent);
verifyEqual(testCase, results.rankA, 1);
end

% Test 5: Single equation
function testSingleEquation(testCase)
A = 2;
b = 6;
results = matriflow_consistency(A, b);
verifyTrue(testCase, results.consistent);
end

% Test 6: Zero matrix with zero RHS
function testZeroMatrix(testCase)
A = zeros(2,2);
b = zeros(2,1);
results = matriflow_consistency(A, b);
verifyTrue(testCase, results.consistent);
end


% Test 7: Empty matrix
function testEmptyMatrix(testCase)
errorCaught = false;
try
    matriflow_consistency([], [1]);
catch
    errorCaught = true;
end
verifyTrue(testCase, errorCaught);
end

% Test 8: Dimension mismatch
function testDimensionMismatch(testCase)
errorCaught = false;
try
    matriflow_consistency([1 2; 3 4], [1; 2; 3]);
catch
    errorCaught = true;
end
verifyTrue(testCase, errorCaught);
end

% Test 9: Non-finite values
function testNonFiniteValues(testCase)
errorCaught = false;
try
    matriflow_consistency([1 Inf], 2);
catch
    errorCaught = true;
end
verifyTrue(testCase, errorCaught);
end

% Test 10: RHS row vector instead of column vector
function testInvalidRHSShape(testCase)
errorCaught = false;
try
    matriflow_consistency([1 2; 3 4], [1 2]);
catch
    errorCaught = true;
end
verifyTrue(testCase, errorCaught);
end
