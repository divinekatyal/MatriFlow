function tests = test_matriflow_industrial_demo

    tests = functiontests(localfunctions);

end


function setupOnce(testCase)

    testDir = fileparts(mfilename('fullpath'));
    projectRoot = fileparts(testDir);

    addpath(fullfile(projectRoot, 'src'));
    addpath(fullfile(projectRoot, 'examples'));

    testCase.TestData.results = ...
        industrial_process_demo(false, false);

end


function testRecycleFlowRates(testCase)

    r = testCase.TestData.results.baseline;

    expected = [ ...
        100 * 0.15 / 0.85; ...
        60 * 0.60 / 0.40; ...
        40 * 0.70 / 0.30];

    verifyEqual(testCase, r.recycleFlow, expected, ...
        'AbsTol', 1e-9);

end


function testProductFlowRates(testCase)

    r = testCase.TestData.results.baseline;

    expected = [ ...
        0.80 * (100 + 100 * 0.15 / 0.85); ...
        0.30 * (60 + 60 * 0.60 / 0.40); ...
        0.10 * (40 + 40 * 0.70 / 0.30)];

    verifyEqual(testCase, r.productFlow, expected, ...
        'AbsTol', 1e-9);

end


function testPurgeFlowRates(testCase)

    r = testCase.TestData.results.baseline;

    expected = [ ...
        0.05 * (100 + 100 * 0.15 / 0.85); ...
        0.10 * (60 + 60 * 0.60 / 0.40); ...
        0.20 * (40 + 40 * 0.70 / 0.30)];

    verifyEqual(testCase, r.purgeFlow, expected, ...
        'AbsTol', 1e-9);

end


function testOverallMaterialBalance(testCase)

    r = testCase.TestData.results.baseline;

    verifyTrue(testCase, r.overallBalance.balanceVerified);

    verifyEqual(testCase, ...
        r.freshFeed, r.productFlow + r.purgeFlow, ...
        'AbsTol', 1e-8);

end


function testSeparatorMaterialBalance(testCase)

    r = testCase.TestData.results.baseline;

    verifyTrue(testCase, r.separatorBalance.balanceVerified);

    verifyEqual(testCase, ...
        r.mixedFlow, ...
        r.productFlow + r.recycleFlow + r.purgeFlow, ...
        'AbsTol', 1e-8);

end


function testRecycleSystemHasUniqueSolution(testCase)

    r = testCase.TestData.results.baseline;

    verifyTrue(testCase, r.workflow.consistent);

    verifyEqual(testCase, r.workflow.status, 'Unique Solution');

    % Existing DOF analyzer output field
    verifyEqual(testCase, r.dof.DOF, 0);

    verifyTrue(testCase, r.consistency.consistent);

end


function testPhysicalFeasibility(testCase)

    r = testCase.TestData.results.baseline;

    verifyTrue(testCase, r.feasibility.feasible);

    verifyEqual(testCase, r.feasibility.violationCount, 0);

end


function testMixerAgreesWithProcessCalculation(testCase)

    r = testCase.TestData.results.baseline;

    verifyEqual(testCase, ...
        r.mixer.componentFlows(:), r.mixedFlow, ...
        'AbsTol', 1e-8);

    verifyLessThan(testCase, norm(r.mixerResidual), 1e-8);

end


function testAllBaselineChecksPass(testCase)

    r = testCase.TestData.results.baseline;

    verifyTrue(testCase, r.verified);

end


function testScenarioFeedIncrease(testCase)

    results = testCase.TestData.results;

    verifyEqual(testCase, ...
        results.scenario.freshFeed, ...
        1.10 .* results.baseline.freshFeed, ...
        'AbsTol', 1e-10);

    verifyTrue(testCase, results.scenario.verified);

    verifyTrue(testCase, ...
        results.scenarioComparison.base.balanceVerified);

    verifyTrue(testCase, ...
        results.scenarioComparison.scenario.balanceVerified);

end


function testSensitivityCoefficients(testCase)

    s = testCase.TestData.results.sensitivity;

    verifyEqual(testCase, s.sensitivity, [1 1 1], ...
        'AbsTol', 1e-8);

    verifyEqual(testCase, s.mostSensitiveComponent, 'A');

end

