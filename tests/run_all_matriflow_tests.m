function run_all_matriflow_tests()
% MatriFlow - Consolidated Test Suite Runner
% Captures individual suite output and extracts Passed/Failed counts.

clc;

projectRoot = fileparts(fileparts(mfilename('fullpath')));
srcFolder = fullfile(projectRoot, 'src');
testFolder = fullfile(projectRoot, 'tests');

addpath(srcFolder);
addpath(testFolder);

testNames = {
    'test_matriflow_mixer.m'
    'test_matriflow_dof.m'
    'test_matriflow_dof_matrix.m'
    'test_matriflow_consistency.m'
    'test_matriflow_solver.m'
    'test_matriflow_multistream_mixer.m'
    'test_matriflow_balance_check.m'
    'test_matriflow_equations.m'
    'test_matriflow_workflow.m'
    'test_matriflow_diagnose.m'
    'test_matriflow_feasibility.m'
    'test_matriflow_stream_diagram.m'
    'test_matriflow_visualize_results.m'
    'test_matriflow_scenario.m'
    'test_matriflow_sensitivity.m'
};

suiteResults = cell(numel(testNames), 1);

totalPassed = 0;
totalFailed = 0;
verifiedSuites = 0;
errorSuites = 0;
unverifiedSuites = 0;

fprintf('\n========================================\n');
fprintf('       MAT RIFLOW FINAL TEST REPORT\n');
fprintf('========================================\n');

for k = 1:numel(testNames)

    testPath = fullfile(testFolder, testNames{k});

    fprintf('\nSuite %d of %d: %s\n', ...
        k, numel(testNames), testNames{k});

    if exist(testPath, 'file') ~= 2
        fprintf('STATUS: MISSING FILE\n');
        errorSuites = errorSuites + 1;
        suiteResults{k} = 'MISSING';
        continue;
    end

    try
        outputText = evalc('run_test_isolated(testPath)');

        fprintf('%s\n', outputText);

        passedToken = regexp(outputText, ...
            'Passed:\s*(\d+)', 'tokens', 'once');

        failedToken = regexp(outputText, ...
            'Failed:\s*(\d+)', 'tokens', 'once');

        if isempty(passedToken) || isempty(failedToken)
            fprintf('STATUS: UNVERIFIED - counts not detected\n');
            unverifiedSuites = unverifiedSuites + 1;
            suiteResults{k} = 'UNVERIFIED';
            continue;
        end

        p = str2double(passedToken{1});
        f = str2double(failedToken{1});

        totalPassed = totalPassed + p;
        totalFailed = totalFailed + f;

        if f == 0
            fprintf('STATUS: PASSED (%d/%d)\n', p, p+f);
            verifiedSuites = verifiedSuites + 1;
            suiteResults{k} = 'PASSED';
        else
            fprintf('STATUS: FAILED (%d failures)\n', f);
            suiteResults{k} = 'FAILED';
        end

    catch ME
        fprintf('STATUS: RUNTIME ERROR\n');
        fprintf('%s\n', ME.message);
        errorSuites = errorSuites + 1;
        suiteResults{k} = 'ERROR';
    end
end

fprintf('\n========================================\n');
fprintf('          CONSOLIDATED SUMMARY\n');
fprintf('========================================\n');

fprintf('Total suites: %d\n', numel(testNames));
fprintf('Verified passing suites: %d\n', verifiedSuites);
fprintf('Unverified suites: %d\n', unverifiedSuites);
fprintf('Suites with errors/missing files: %d\n', errorSuites);
fprintf('Total reported passed tests: %d\n', totalPassed);
fprintf('Total reported failed tests: %d\n', totalFailed);

if verifiedSuites == numel(testNames) && ...
        totalFailed == 0 && unverifiedSuites == 0 && errorSuites == 0
    fprintf('\nALL 15 SUITES VERIFIED SUCCESSFULLY.\n');
else
    fprintf('\nVERIFICATION INCOMPLETE - REVIEW THE SUITES ABOVE.\n');
end

end

function run_test_isolated(testPath)
run(testPath);
end


