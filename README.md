# MatriFlow

### Explainable Material Balance Solver & Diagnostic Tool

MatriFlow is a MATLAB-based computational Chemical Engineering project designed to solve material balance problems with transparent calculations, verification, and error diagnosis.

## Current Features

- Two-feed mixer material balance solver
- Total mass balance calculation
- Component A and B balance calculation
- Outlet composition calculation
- Input validation
- Automated balance verification
- Automated testing using MATLAB assert

## Example

Two feeds are mixed:

- Feed 1: 100 kg/h, mass fraction of A = 0.20
- Feed 2: 200 kg/h, mass fraction of A = 0.50

Calculated outlet:

- Total flow: 300 kg/h
- Component A: 120 kg/h
- Component B: 180 kg/h
- Outlet mass fraction of A: 0.40
- Outlet mass fraction of B: 0.60

## Technology

- MATLAB

## Project Status

Early development. The current version implements and tests a basic two-feed mixer model.

## Future Development

- Multicomponent material balance solver
- Multiple process streams
- Degrees-of-freedom analysis
- Equation explanations
- Error diagnosis
- Process flow visualization
- Scenario analysis
