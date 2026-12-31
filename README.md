 
# MatriFlow — Explainable Material Balance Solver & Diagnostic Toolkit

MatriFlow is a MATLAB-based Chemical Engineering computational toolkit developed to solve, analyze, verify, and diagnose material balance problems in chemical processes.

It combines material balance calculations, linear algebra, degrees-of-freedom analysis, consistency checks, feasibility diagnostics, and process visualization in one modular toolkit.

## Key Features

- Two-feed and multistream, multicomponent mixing calculations
- Degrees-of-freedom (DOF) and matrix-rank analysis
- Linear system solving and consistency diagnostics
- Total and component material balance verification
- Physical feasibility checks
- Material balance equation generation
- Stream diagrams and graphical result visualization
- Scenario comparison and sensitivity analysis
- Industrial process case study with recycle and purge streams

## Industrial Process Case Study

MatriFlow includes a three-component steady-state process model featuring:

- Fresh feed and multicomponent mixing
- Recycle stream calculations
- Product and purge stream separation
- Recycle equation solving
- Overall and separator material balance verification
- Degrees-of-freedom and consistency analysis
- Physical feasibility checks
- A 10% increased-feed scenario
- Sensitivity analysis

### Process Visualization

**Industrial Process Flow Diagram**

![Industrial Process Diagram](results/industrial_process_diagram.png)

**Component Stream Comparison**

![Industrial Stream Comparison](results/industrial_stream_comparison.png)

Generated engineering results are available in `results/industrial_process_results.txt`.

## Example: Multicomponent Mixing

Consider two feed streams:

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

Assumptions: steady-state operation, no chemical reaction, no accumulation, and no material loss.

## Technology Stack

- MATLAB
- Matrix computations and linear algebra
- Numerical analysis
- MATLAB function-based unit testing
- Data visualization

## Running the Project

Open MATLAB and navigate to the project directory:

```matlab
cd('path/to/MatriFlow');

addpath(fullfile(pwd, 'src'));

run(fullfile('examples', 'example_mixer.m'));
```

To run the industrial process demonstration:

```matlab
run(fullfile('examples', 'industrial_process_demo.m'));
```

## Testing and Verification

Run the complete test suite:

```matlab
addpath(fullfile(pwd, 'tests'));

results = runtests('tests');

disp(results);
assertSuccess(results);
```

**Latest verification:**

- Tests passed: 68
