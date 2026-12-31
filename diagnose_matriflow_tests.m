function diagnose_matriflow_tests()

clc;

projectRoot = fileparts(mfilename('fullpath'));
srcFolder = fullfile(projectRoot,'src');
testFolder = fullfile(projectRoot,'tests');
resultsFolder = fullfile(projectRoot,'results');

if ~exist(resultsFolder,'dir')
    mkdir(resultsFolder);
end

logFile = fullfile(resultsFolder,'final_test_log.txt');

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

addpath(srcFolder);
addpath(testFolder);

fid = fopen(logFile,'w');

if fid == -1
    error('Could not create the test log file.');
end

cleanupObj = onCleanup(@() fclose(fid));

fprintf('\nMATRIFlow Diagnostic Test Run\n');
fprintf('=============================\n');

for k = 1:numel(testNames)

    testPath = fullfile(testFolder,testNames{k});

    fprintf('\nTEST %d: %s\n',k,testNames{k});
    fprintf(fid,'\nTEST %d: %s\n',k,testNames{k});

    if exist(testPath,'file') ~= 2
        msg = 'MISSING TEST FILE';
        fprintf('%s\n',msg);
        fprintf(fid,'%s\n',msg);
        continue;
    end

    try
        output = evalc('run_test_isolated(testPath)');

        fprintf('%s\n',output);
        fprintf(fid,'%s\n',output);

    catch ME
        fprintf('RUNTIME ERROR: %s\n',ME.message);
        fprintf(fid,'RUNTIME ERROR: %s\n',ME.message);
    end
end

fprintf('\nAll 15 test scripts attempted.\n');
fprintf(fid,'\nAll 15 test scripts attempted.\n');

fprintf('\nFull log saved to:\n%s\n',logFile);

end

function run_test_isolated(testPath)
run(testPath);
end
