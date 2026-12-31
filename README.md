# MatriFlow
### Explainable Material Balance Solver & Diagnostic Toolkit

A MATLAB-based Chemical Engineering project for solving, analyzing, verifying, and visualizing material balance problems.

MatriFlow combines engineering calculations with mathematical diagnostics and automated verification to make material balance solutions more systematic, transparent, and reliable.

---

## Project Overview

Material balance calculations are fundamental to Chemical Engineering. However, obtaining a numerical answer is only one part of solving an engineering problem. The solution must also be mathematically consistent, physically meaningful, and properly verified.

MatriFlow addresses this through an integrated computational toolkit that helps users:

- Formulate and solve material balance problems.
- Analyze unknowns and degrees of freedom.
- Identify inconsistent equation systems.
- Verify total and component material balances.
- Check the physical feasibility of calculated flow rates.
- Visualize process streams and calculated results.
- Compare operating scenarios and investigate balance sensitivity.

## Key Features

| Feature | Description |
|---|---|
| Material Balance Solver | Solves two-feed and multistream mixing problems. |
| DOF Analysis | Evaluates the relationship between unknowns and independent equations. |
| Equation System Analysis | Checks mathematical consistency and solvability. |
| Balance Verification | Evaluates total and component balance closure. |
| Feasibility Checking | Identifies negative calculated flow rates. |
| Process Visualization | Generates stream diagrams and flow comparisons. |
| Scenario Analysis | Compares alternative operating conditions. |
| Sensitivity Analysis | Evaluates changes in material balance residuals. |
| Industrial Process Model | Simulates a simplified recycle-and-purge process. |

---

## Industrial Process Demonstration

MatriFlow includes a three-component steady-state process model incorporating fresh feed, mixing, separation, recycle, product, and purge streams.

The model calculates component flow rates and verifies the overall and individual component material balances.

### Process Flow Diagram

![MatriFlow Industrial Process Diagram](results/industrial_process_diagram.png)

### Component Stream Comparison

![MatriFlow Industrial Stream Comparison](results/industrial_stream_comparison.png)

### Baseline Process Results

| Stream | Flow Rate |
|---|---:|
| Fresh feed | 200.0000 kg/h |
| Recycle | 200.9804 kg/h |
| Mixed stream | 400.9804 kg/h |
| Product | 152.4510 kg/h |
| Purge | 47.5490 kg/h |

**Model verification:**
- Degrees of freedom: 0
- Overall material balance: Verified
- Separator balance: Verified
- Physical feasibility: Verified
- All model checks: Passed

### Scenario Analysis

A second scenario increases the fresh feed by 10%.

With fixed component split fractions, the model calculates the corresponding changes in recycle, product, purge, and mixed-stream flow rates.

The scenario comparison confirms that both operating cases satisfy the specified material balance conditions.

**Generated report:** `results/industrial_process_results.txt`

---

## Two-Feed Mixer Example

The mixer demonstration evaluates the mixing of two feed streams under steady-state, nonreactive conditions.

### Input Conditions

| Parameter | Feed 1 | Feed 2 |
|---|---:|---:|
| Flow rate | 100 kg/h | 200 kg/h |
| Mass fraction A | 0.20 | 0.50 |
| Mass fraction B | 0.80 | 0.50 |

### Calculated Results

| Parameter | Result |
|---|---:|
| Total outlet flow | 300 kg/h |
| Component A | 120 kg/h |
| Component B | 180 kg/h |
| Outlet mass fraction A | 0.40 |
| Outlet mass fraction B | 0.60 |
| Material balance | Verified |

Generated files:

- `results/mixer_results.mat`
- `results/mixer_results.txt`

---

## Running the Project

### Requirements

- MATLAB
- MatriFlow project files

### 1. Open the Project

Navigate to the MatriFlow root directory in MATLAB.

For the current MATLAB Drive setup:

```matlab
cd('/MATLAB Drive/MatriFlow')
```

### 2. Add the Required Folders

Run the following commands in the MATLAB Command Window:

```matlab
addpath('/MATLAB Drive/MatriFlow/src')
addpath('/MATLAB Drive/MatriFlow/examples')
```

### 3. Run the Mixer Example

```matlab
example_mixer()
```

### 4. Run the Industrial Process Demonstration

```matlab
industrial_process_demo
```

### 5. Run the Automated Test Suite

```matlab
addpath('/MATLAB Drive/MatriFlow/tests')
runtests('tests')
```

MATLAB displays the test results after execution.

---

## Testing and Verification

MatriFlow includes an automated test suite covering its main computational and diagnostic modules.

Testing includes:

- Material balance calculations.
- Multistream mixing.
- Degree-of-freedom analysis.
- Equation-system consistency.
- Balance verification.
- Physical feasibility.
- Process workflows and diagnostics.
- Stream diagrams and visualization.
- Scenario and sensitivity analysis.
- Industrial recycle-and-purge calculations.

### Latest Verified Results

| Test Metric | Result |
|---|---:|
| Passed | **68** |
| Failed | **0** |
| Incomplete | **0** |

The complete test suite was successfully executed using MATLAB's automated testing framework.

---

## Engineering Assumptions and Limitations

The current industrial process model assumes:

- Steady-state operation.
- No chemical reaction.
- No material accumulation.
- No material loss outside defined streams.
- Fixed component split fractions.
- All flow rates expressed in kg/h.

**Current limitations:**

- Separator split fractions are specified inputs rather than predicted equipment performance.
- Detailed equipment design is not included.
- Thermodynamic and kinetic calculations are outside the current scope.
- Sensitivity analysis evaluates balance residuals while holding outlet flows fixed.
- Physical feasibility checks focus on nonnegative flow rates and do not establish complete operational feasibility.

These boundaries define the scope of the current model.

---

## Technology Stack

- MATLAB
- Matrix computations and linear algebra
- Numerical analysis
- Material balance modeling
- Automated function-based testing
- Engineering visualization

---

## Project Objective

MatriFlow demonstrates how Chemical Engineering fundamentals can be integrated with computational methods to develop transparent and verifiable engineering tools.

Its focus is not only on obtaining numerical solutions, but also on understanding the structure, consistency, and physical validity of the underlying material balance problem.

---

**Project:** MatriFlow  
**Domain:** Chemical Engineering  
**Platform:** MATLAB  

