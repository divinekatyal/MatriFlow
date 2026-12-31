# MatriFlow
### Explainable Material Balance Solver & Diagnostic Tool

MatriFlow is a MATLAB-based Chemical Engineering project designed to solve, analyze, verify, and visualize material balance problems.

It combines numerical solvers with diagnostic tools to help users understand not only the calculated results, but also the mathematical and physical consistency of a solution.

## Project Objectives

- Solve material balance problems using linear algebra.
- Analyze degrees of freedom (DOF).
- Check mathematical consistency of balance equations.
- Verify total and component material balances.
- Diagnose common equation and feasibility problems.
- Generate material balance equations and stream diagrams.
- Visualize numerical results.
- Compare baseline and modified scenarios.
- Perform basic input sensitivity analysis.

## Features

1. Two-Feed Mixer Solver
2. Basic Degree of Freedom Analyzer
3. Matrix-Based DOF Analyzer
4. Matrix Consistency Analyzer
5. Linear System Solver
6. Multistream Multicomponent Mixer
7. Material Balance Verification
8. Explainable Equation Generator
9. Integrated Material Balance Workflow
10. Intelligent Error Diagnosis
11. Physical Feasibility Checker
12. Material Balance Stream Diagram Generator
13. Material Balance Results Visualization
14. Scenario / What-If Analyzer
15. Sensitivity Analysis

## Project Structure

- `src/` — MATLAB computational functions
- `tests/` — Automated test suites
- `examples/` — Demonstration engineering problems
- `results/` — Saved numerical outputs and visualizations

## Technology

- MATLAB
- Matrix operations and linear algebra
- Numerical rank and consistency analysis
- Material balance equations
- Engineering data visualization

## Chemical Engineering Foundation

The project is based on fundamental chemical process principles, including:

- Conservation of mass
- Total and component material balances
- Degrees of freedom
- Linear equation systems
- Steady-state balance assumptions
- Physical feasibility of calculated flow rates

Reference:

Richard M. Felder, Ronald W. Rousseau, and Lisa G. Bullard, *Elementary Principles of Chemical Processes*.

## Limitations

MatriFlow is an educational and computational engineering project.

Numerical balance closure alone does not guarantee that a process model is physically correct. Process assumptions, input data, units, and physical feasibility must also be examined.

Scenario and sensitivity modules currently analyze supplied numerical cases and balance responses. They do not constitute a general predictive process simulator.

## Future Development

Potential future extensions include:

- Reactive material balances
- Recycle and purge systems
- Nonlinear process models
- More advanced optimization
- Expanded process simulation capabilities

## Author

Developed by a Chemical Engineering student as a computational engineering project using MATLAB, with a focus on material balance solving, numerical analysis, and explainable engineering diagnostics.

