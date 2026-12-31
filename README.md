# MatriFlow
### Explainable Material Balance Solver & Diagnostic Toolkit

**MatriFlow** is a MATLAB-based Chemical Engineering computational toolkit developed to solve, analyze, verify, and diagnose material balance problems in chemical processes.

It integrates material balance calculations, linear algebra, degrees-of-freedom analysis, consistency checking, feasibility diagnostics, and visualization into a modular engineering workflow.

## Core Capabilities

- **Material Balance Calculations:** Two-feed and multistream, multicomponent mixing.
- **Degrees of Freedom Analysis:** Equation counting and matrix-rank-based analysis.
- **Linear System Analysis:** Solving and classifying unique, underdetermined, and inconsistent systems.
- **Balance Verification:** Total and component balance residual checks.
- **Equation Generation:** Structured material balance equations and explanations.
- **Process Diagnostics:** Consistency, feasibility, and error analysis.
- **Visualization:** Stream diagrams and material balance plots.
- **Scenario Analysis:** Comparison of baseline and modified process cases.
- **Sensitivity Analysis:** Evaluation of inlet perturbations and their effect on balance residuals.

## Technology

- MATLAB
- Matrix computations and linear algebra
- MATLAB function-based unit testing
- Engineering data visualization

## Example: Two-Feed Material Balance

A mixer receives two feed streams:

| Parameter | Feed 1 | Feed 2 |
|---|---:|---:|
| Flow rate | 100 kg/h | 200 kg/h |
| Component A | 20% | 50% |
| Component B | 80% | 50% |

**Calculated outlet:**
- Total flow rate: 300 kg/h
- Component A: 120 kg/h
- Component B: 180 kg/h
- Outlet composition: 40% A and 60% B

The total and component mass balances close under steady-state, non-reactive, no-loss assumptions.

## Execution

```matlab
cd('path/to/MatriFlow');
addpath(fullfile(pwd, 'src'));

run(fullfile('examples', 'example_mixer.m'));
```

## Testing & Verification

Run the complete automated test collection:

```matlab
addpath(fullfile(pwd, 'tests'));

results = runtests('tests');
disp(results);
assertSuccess(results);
```

**Latest complete test execution:**

| Metric | Result |
|---|---:|
| Tests passed | 57 |
| Failed | 0 |
| Incomplete | 0 |
| Execution time | 0.56119 seconds |

## Engineering Scope & Limitations

MatriFlow primarily addresses steady-state, non-reactive material balances. Numerical rank and tolerance choices affect linear-system classification. Feasibility checks do not replace comprehensive process validation. Scenario and sensitivity modules provide diagnostic comparisons rather than validated plant predictions.

MatriFlow is an educational and computational engineering toolkit, not a certified industrial process simulation package.

## Technical Reference

Felder, R. M., Rousseau, R. W., & Bullard, L. G. *Elementary Principles of Chemical Processes*.

**Domain:** Chemical Engineering | Process Calculations | Computational Engineering

**Platform:** MATLAB
