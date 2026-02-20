# OpenFOAM 12 Transient Simulation Setup Notes

## Current Case Analysis

### Existing Files:
- **0/U** - Velocity field with boundary conditions (inlet, outlet, wall, world)
- **0/k** - Turbulent kinetic energy field
- **0/omega** - Specific dissipation rate field
- **0/p** - Pressure field
- **constant/turbulenceProperties** - RAS turbulence model (kOmegaSST)
- **constant/transportProperties** - Newtonian viscosity (1e-05)
- **system/controlDict** - Currently configured for snappyHexMesh
- **system/fvSchemes** - Currently configured for displacement solver
- **system/fvSolution** - Currently configured for displacement solver

### Missing Files for Transient Simulation:
- **0/nut** - Turbulent viscosity field (required for RAS models)

## Tutorial Findings

### Required Files for Transient Simulation:
1. **controlDict** - Must specify:
   - `application pimpleFoam` (for transient incompressible flow)
   - `startTime 0`
   - `endTime` (simulation duration)
   - `deltaT` (time step size)
   - `writeControl timeStep` or `runTime`
   - `writeInterval` (output frequency)

2. **fvSchemes** - Must specify:
   - `ddtSchemes default Euler` (for transient)
   - `divSchemes` for all fields (U, k, omega, p)
   - `gradSchemes default Gauss linear`
   - `laplacianSchemes default Gauss linear orthogonal`
   - `interpolationSchemes default linear`
   - `snGradSchemes default orthogonal`

3. **fvSolution** - Must specify:
   - `solvers` for p, U, k, omega
   - `PIMPLE` block with:
     - `momentumPredictor yes`
     - `nOuterCorrectors` (typically 1)
     - `nCorrectors` (typically 2)
     - `nNonOrthogonalCorrectors` (typically 0)

4. **0/nut** - Turbulent viscosity field with:
   - `dimensions [0 2 -1 0 0 0 0]`
   - `internalField uniform 0`
   - `boundaryField` with appropriate wall functions

## Setup Plan

### Step 1: Create 0/nut file
- Based on cavity tutorial and dahl tutorial
- Use nutkWallFunction for wall boundaries
- Use calculated for internal and non-wall boundaries

### Step 2: Update system/controlDict
- Change application to pimpleFoam
- Set appropriate startTime, endTime, deltaT
- Configure writeControl and writeInterval

### Step 3: Update system/fvSchemes
- Add ddtSchemes with Euler
- Add divSchemes for all fields
- Keep existing gradSchemes, laplacianSchemes, interpolationSchemes, snGradSchemes

### Step 4: Update system/fvSolution
- Add solvers for p, U, k, omega
- Add PIMPLE block with appropriate settings

### Step 5: Run Simulation
- Use pimpleFoam for transient simulation
- Monitor for convergence and stability