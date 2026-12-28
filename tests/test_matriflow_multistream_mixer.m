function tests = test_matriflow_multistream_mixer
tests = functiontests(localfunctions);
end

% Test 1: Three feeds and two components
function testThreeFeedsTwoComponents(testCase)
F = [100; 200; 50];
X = [0.2 0.8; 0.5 0.5; 1 0];

r = matriflow_multistream_mixer(F,X);

verifyEqual(testCase,r.totalFlow,350);
verifyEqual(testCase,r.componentFlows,[170 180]);
verifyEqual(testCase,r.outletComposition,[170/350 180/350], ...
    'AbsTol',1e-10);
verifyTrue(testCase,r.balanceVerified);
end

% Test 2: Two feeds and three components
function testTwoFeedsThreeComponents(testCase)
F = [100; 200];
X = [0.2 0.3 0.5; 0.4 0.4 0.2];

r = matriflow_multistream_mixer(F,X);

verifyEqual(testCase,r.totalFlow,300);
verifyEqual(testCase,r.componentFlows,[100 110 90]);
verifyEqual(testCase,r.numComponents,3);
end

% Test 3: Equal compositions
function testEqualCompositions(testCase)
F = [50; 150];
X = [0.3 0.7; 0.3 0.7];

r = matriflow_multistream_mixer(F,X);

verifyEqual(testCase,r.outletComposition,[0.3 0.7], ...
    'AbsTol',1e-10);
end

% Test 4: Pure component feeds
function testPureComponentFeeds(testCase)
F = [100; 200];
X = [1 0; 0 1];

r = matriflow_multistream_mixer(F,X);

verifyEqual(testCase,r.componentFlows,[100 200]);
verifyEqual(testCase,r.outletComposition,[1/3 2/3], ...
    'AbsTol',1e-10);
end

% Test 5: One feed has zero flow
function testZeroFlowFeed(testCase)
F = [0; 100];
X = [0.5 0.5; 0.2 0.8];

r = matriflow_multistream_mixer(F,X);

verifyEqual(testCase,r.totalFlow,100);
verifyEqual(testCase,r.outletComposition,[0.2 0.8], ...
    'AbsTol',1e-10);
end

% Test 6: Negative flow rate
function testNegativeFlow(testCase)
verifyError(testCase, ...
    @() matriflow_multistream_mixer([-1; 10],[0.5 0.5; 0.2 0.8]), ...
    'MatriFlow:NegativeFlowRates');
end

% Test 7: Composition fraction above 1
function testFractionAboveOne(testCase)
verifyError(testCase, ...
    @() matriflow_multistream_mixer([10;20],[1.2 -0.2;0.5 0.5]), ...
    'MatriFlow:InvalidCompositionFractions');
end

% Test 8: Composition row does not sum to 1
function testCompositionSum(testCase)
verifyError(testCase, ...
    @() matriflow_multistream_mixer([10;20],[0.2 0.2;0.5 0.5]), ...
    'MatriFlow:CompositionSumError');
end

% Test 9: Feed and composition dimensions mismatch
function testDimensionMismatch(testCase)
verifyError(testCase, ...
    @() matriflow_multistream_mixer([10;20],[0.5 0.5]), ...
    'MatriFlow:DimensionMismatch');
end

% Test 10: All feed rates are zero
function testZeroTotalFlow(testCase)
verifyError(testCase, ...
    @() matriflow_multistream_mixer([0;0],[0.5 0.5;0.2 0.8]), ...
    'MatriFlow:ZeroTotalFlow');
end

% Test 11: Non-finite feed rate
function testNonFiniteFlow(testCase)
verifyError(testCase, ...
    @() matriflow_multistream_mixer([10;Inf],[0.5 0.5;0.2 0.8]), ...
    'MatriFlow:NonFiniteFlowRates');
end

% Test 12: Non-finite composition
function testNonFiniteComposition(testCase)
verifyError(testCase, ...
    @() matriflow_multistream_mixer([10;20],[0.5 0.5;NaN 0.8]), ...
    'MatriFlow:NonFiniteCompositions');
end
