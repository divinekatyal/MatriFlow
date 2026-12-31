# MatriFlow
### An Explainable Material Balance Solver & Diagnostic Toolkit

**MatriFlow** is a MATLAB-based Chemical Engineering computational project designed to solve, verify, and diagnose material balance problems through numerical methods and systematic engineering checks.

The toolkit brings together material balance calculations, linear algebra, degree-of-freedom analysis, consistency evaluation, physical feasibility checks, and process visualization.

Its central objective is not simply to calculate unknown flow rates, but to make the reasoning behind a material balance solution transparent and verifiable.

---

## 1. Engineering Objectives

Material balance problems are fundamental to Chemical Engineering. However, obtaining a numerical solution does not necessarily mean that a system is mathematically consistent or physically meaningful.

MatriFlow addresses this distinction through a structured computational workflow:

1. Formulate material balance equations.
2. Evaluate the degrees of freedom.
3. Examine mathematical consistency.
4. Solve the resulting equation system.
5. Check physical feasibility.
6. Verify overall and component balances.
7. Visualize and interpret the results.

This approach helps distinguish between a solvable mathematical system and an engineering solution that satisfies the specified balance and feasibility conditions.

---

## 2. Core Capabilities

| Module | Engineering Function |
|---|---|
| Material Balance Solver | Calculates component and total flow rates |
| Multistream Mixer | Handles multiple feed streams |
| DOF Analyzer | Evaluates independent equations and unknowns |
| Equation System Analyzer | Examines rank, consistency, and solvability |
| Balance Verification | Checks total and component balance closure |
| Feasibility Checker | Identifies negative flow-rate solutions |
| Stream Diagram Generator | Visualizes process streams |
| Scenario Analyzer | Compares alternative balance cases |
| Sensitivity Analyzer | Examines changes in balance residuals |
| Industrial Process Model | Evaluates recycle and purge operations |

---

## 3. Industrial Process Case Study

One of the main demonstrations in MatriFlow is a simplified three-component steady-state process incorporating:

- Fresh feed streams
- Recycle stream
- Mixing operation
- Product stream
- Purge stream
- Component-wise separator splits

The model uses specified component split fractions to calculate the recycle, product, and purge flow rates.

### Process Flow Diagram

![MatriFlow Industrial Process Diagram](results/industrial_process_diagram.png)

### Component Stream Comparison

![MatriFlow Industrial Stream Comparison](results/industrial_stream_comparison.png)

### Baseline Operating Conditions

Fresh feed composition:

| Component | Fresh Feed (kg/h) |
|---|---:|
| A | 100 |
| B | 60 |
| C | 40 |
| **Total** | **200** |

Calculated process streams:

| Stream | Flow Rate (kg/h) |
|---|---:|
| Fresh feed | 200.0000 |
| Recycle | 200.9804 |
| Mixed stream | 400.9804 |
| Product | 152.4510 |
| Purge | 47.5490 |

### Mathematical Formulation

For component \(i\), the recycle balance is:

\[
R_i=r_i(F_i+R_i)
\]

Rearranging:

\[
R_i=\frac{r_iF_i}{1-r_i}
\]

where:

- \(F_i\) = fresh feed component flow rate
- \(R_i\) = recycle component flow rate
- \(r_i\) = specified recycle fraction

The mixed stream is:

\[
M_i=F_i+R_i
\]

The separator divides the mixed stream into product, recycle, and purge:

\[
M_i=P_i+R_i+U_i
\]

The overall process balance is:

\[
F_{\text{fresh}}=P_{\text{total}}+U_{\text{total}}
\]

Recycle is an internal stream and therefore cancels from the overall process balance.

### Model Verification

The baseline and alternative operating scenario both satisfy:

- Zero degrees of freedom for the formulated recycle equation system.
- Overall material balance closure.
- Component-wise separator balance closure.
- Nonnegative flow-rate feasibility.
- Successful model verification.

### Scenario Analysis

A second operating case increases fresh feed by 10%.

Because the model uses fixed component split fractions and linear steady-state balances, all calculated process stream rates increase proportionally by 10%.

The comparison demonstrates how MatriFlow evaluates alternative operating conditions while retaining the same model assumptions.

### Sensitivity Analysis

The current sensitivity module independently perturbs each inlet component flow while holding outlet flows fixed.

The resulting sensitivity coefficients are:

| Component | Coefficient |
|---|---:|
| A | 1.000000 |
| B | 1.000000 |
| C | 1.000000 |

These coefficients describe the response of the material balance residual to the specified inlet perturbations. They are not predictions of actual plant operating response.

**Generated industrial report:** `results/industrial_process_results.txt`

---

## 4. Two-Feed Mixer Demonstration

MatriFlow also includes a fundamental two-feed mixing example.

### Input Conditions

| Parameter | Feed 1 | Feed 2 |
|---|---:|---:|
| Total flow (kg/h) | 100 | 200 |
| Mass fraction A | 0.20 | 0.50 |
| Mass fraction B | 0.80 | 0.50 |

### Calculated Outlet

| Parameter | Result |
|---|---:|
| Total flow | 300 kg/h |
| Component A | 120 kg/h |
| Component B | 180 kg/h |
| Mass fraction A | 0.40 |
| Mass fraction B | 0.60 |

Both total and component material balance residuals are zero.

Generated outputs:

- `results/mixer_results.mat`
- `results/mixer_results.txt`

---

## 5. Running MatriFlow

### Requirements

- MATLAB
- MatriFlow project files
- MATLAB access to the project folders

### Step 1: Open the Project

Open MATLAB and navigate to the main `MatriFlow` folder.

For the current MATLAB Drive setup:

```matlab
cd('/MATLAB Drive/MatriFlow')
```

### Step 2: Add Required Folders

Run these commands in the MATLAB Command Window:

```matlab
addpath('/MATLAB Drive/MatriFlow/src')
addpath('/MATLAB Drive/MatriFlow/examples')
```

### Step 3: Execute the Mixer Example

```matlab
example_mixer()
```

This calculates the outlet flow rates, verifies expected values, and saves the numerical and text reports.

### Step 4: Execute the Industrial Demonstration

```matlab
industrial_process_demo
```

This runs the recycle-and-purge model and generates its report and visualizations.

### Step 5: Execute the Automated Test Suite

Add the test directory:

```matlab
addpath('/MATLAB Drive/MatriFlow/tests')
```

Run all tests:

```matlab
runtests('tests')
```

MATLAB displays the test results automatically. The latest verified execution produced 68 passed tests, with no failures or incomplete tests.

---

## 6. Testing and Verification

MatriFlow uses MATLAB's automated testing framework to evaluate its computational modules.

The test suite covers:

- Material balance calculations
- Multistream mixing
- Degree-of-freedom analysis
- Linear equation systems
- Mathematical consistency
- Material balance verification
- Physical feasibility
- Process workflows and diagnostics
- Stream diagrams and visualization
- Scenario and sensitivity analysis
- Industrial recycle-and-purge calculations

### Latest Verified Test Results

| Metric | Result |
|---|---:|
| Tests passed | **68** |
| Tests failed | **0** |
| Incomplete tests | **0** |
| Execution time | **1.709 seconds** |

These results correspond to the latest full test execution confirmed during project development.

---

## 7. Engineering Assumptions and Limitations

The industrial process model assumes:

- Steady-state operation.
- No chemical reaction.
- No material accumulation.
- No material loss outside the defined streams.
- Fixed component split fractions.
- Flow rates expressed in kg/h.

The current implementation is a simplified material balance model, not a complete industrial process simulator.

In particular:

- Separator split fractions are specified inputs, not calculated equipment performance.
- No detailed equipment design is included.
- Thermodynamic and kinetic calculations are outside the current scope.
- The sensitivity module evaluates balance residuals with fixed outlet flows.
- Nonnegative flow-rate checks do not establish complete thermodynamic or operational feasibility.

These limitations define the current model boundary and provide a foundation for future development.

---

## 8. Technology Stack

- **Programming:** MATLAB
- **Numerical Methods:** Matrix operations and linear algebra
- **Engineering Domain:** Chemical Engineering material balances
- **Verification:** Automated function-based testing
- **Visualization:** MATLAB plotting and process diagrams
- **Analysis:** Degree-of-freedom, consistency, scenario, and sensitivity diagnostics

---

## 9. Future Development

Potential extensions include:

- More complex process configurations.
- Multiple interconnected unit operations.
- Improved equation-system diagnostics.
- Expanded component and stream handling.
- More advanced sensitivity analysis.
- Additional industrial case studies.

---

## 10. Project Significance

MatriFlow explores the connection between Chemical Engineering fundamentals and computational problem-solving.

By integrating material balance calculations with mathematical diagnostics, physical checks, automated testing, and visualization, it provides a structured approach to understanding and verifying process calculations.

**The guiding principle behind MatriFlow is simple: a useful engineering solution should not only produce an answer, but also make that answer understandable and verifiable.**

---

**Project:** MatriFlow  
**Domain:** Chemical Engineering  
**Platform:** MATLAB  
**Developer:** Chemical Engineering Student
