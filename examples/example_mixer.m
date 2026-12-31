% MatriFlow - Two Feed Mixer Example
% Explainable Material Balance Solver & Diagnostic Tool
%
% Engineering problem:
% Feed 1: 100 kg/h, 20 wt% Component A
% Feed 2: 200 kg/h, 50 wt% Component A
%
% Assumptions:
% - Steady-state operation
% - No chemical reaction
% - No accumulation
% - No material losses
%
% This example demonstrates:
% - Material balance calculation
% - Solver result verification
% - Engineering assertions
% - Saving numerical and readable results

clc;
clear;
close all;

%% 1. Define Feed Conditions

F1 = 100;       % Feed 1 flow rate (kg/h)
F2 = 200;       % Feed 2 flow rate (kg/h)

xA1 = 0.20;     % Mass fraction of A in Feed 1
xA2 = 0.50;     % Mass fraction of A in Feed 2

fprintf('====================================\n');
fprintf('MatriFlow - Two Feed Mixer Example\n');
fprintf('====================================\n\n');

fprintf('Feed 1 = %.2f kg/h\n', F1);
fprintf('Feed 2 = %.2f kg/h\n\n', F2);

%% 2. Run MatriFlow Mixer Solver

results = matriflow_mixer(F1, F2, xA1, xA2);

%% 3. Display Results

fprintf('Total Outlet Flow = %.2f kg/h\n', ...
    results.totalFlow);

fprintf('Component A Outlet = %.2f kg/h\n', ...
    results.componentA);

fprintf('Component B Outlet = %.2f kg/h\n\n', ...
    results.componentB);

fprintf('Outlet Mass Fraction of A = %.4f\n', ...
    results.xA);

fprintf('Outlet Mass Fraction of B = %.4f\n\n', ...
    results.xB);

%% 4. Verify Expected Engineering Results

assert(abs(results.totalFlow - 300) < 1e-6);
assert(abs(results.componentA - 120) < 1e-6);
assert(abs(results.componentB - 180) < 1e-6);
assert(abs(results.xA - 0.40) < 1e-6);
assert(abs(results.xB - 0.60) < 1e-6);
assert(results.balanceVerified == true);

fprintf('Example verification successful.\n');

%% 5. Create Results Folder If Necessary

if ~exist('results', 'dir')
    mkdir('results');
end

%% 6. Save MATLAB Numerical Results

save(fullfile('results', 'mixer_results.mat'), ...
    'F1', 'F2', 'xA1', 'xA2', 'results');

%% 7. Save Readable Engineering Report

fileID = fopen(fullfile('results', 'mixer_results.txt'), 'w');

if fileID == -1
    error('Unable to create mixer_results.txt');
end

fprintf(fileID, 'MatriFlow - Two Feed Mixer Results\n');
fprintf(fileID, '====================================\n\n');

fprintf(fileID, 'Feed 1 Flow: %.2f kg/h\n', F1);
fprintf(fileID, 'Feed 1 Mass Fraction A: %.4f\n\n', xA1);

fprintf(fileID, 'Feed 2 Flow: %.2f kg/h\n', F2);
fprintf(fileID, 'Feed 2 Mass Fraction A: %.4f\n\n', xA2);

fprintf(fileID, 'Total Outlet Flow: %.2f kg/h\n', ...
    results.totalFlow);

fprintf(fileID, 'Component A Outlet: %.2f kg/h\n', ...
    results.componentA);

fprintf(fileID, 'Component B Outlet: %.2f kg/h\n', ...
    results.componentB);

fprintf(fileID, 'Outlet Mass Fraction A: %.4f\n', ...
    results.xA);

fprintf(fileID, 'Outlet Mass Fraction B: %.4f\n\n', ...
    results.xB);

fprintf(fileID, 'Balance Verification: %d\n', ...
    results.balanceVerified);

fprintf(fileID, '\nExample verification successful.\n');

fclose(fileID);

%% 8. Completion Message

fprintf('Results saved successfully:\n');
fprintf('results/mixer_results.mat\n');
fprintf('results/mixer_results.txt\n');

fprintf('\nMatriFlow mixer example completed.\n');

