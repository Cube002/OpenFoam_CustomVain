# OpenFOAM Case Setup

## Overview
This is an OpenFOAM case for simulating flow through a custom Vain geometry with inlet and outlet boundaries.

## Directory Structure
```
customVain2_OpenCode_Meshed/
├── 0/                          # Initial boundary conditions
│   ├── U                      # Velocity field
│   ├── p                      # Pressure field
│   ├── k                      # Turbulent kinetic energy
│   └── omega                  # Specific dissipation rate
├── constant/
│   ├── polyMesh/              # Polyhedral mesh (after meshing)
│   ├── triSurface/            # STL geometry files
│   │   ├── inlet.stl
│   │   ├── outlet.stl
│   │   ├── wall.stl
│   │   ├── inlet.eMesh.gz
│   │   ├── outlet.eMesh.gz
│   │   └── wall.eMesh.gz
│   ├── transportProperties    # Fluid properties
│   └── turbulenceProperties   # Turbulence model settings
├── processor*/                 # Parallel processing folders (created during meshing)
├── system/
│   ├── blockMeshDict          # Base mesh definition
│   ├── snappyHexMeshDict      # Snapping and refinement settings
│   ├── surfaceFeaturesDict    # Feature edge extraction
│   ├── decomposeParDict       # Parallel decomposition settings
│   ├── meshQualityDict        # Mesh quality criteria
│   ├── fvSchemes              # Discretization schemes
│   ├── fvSolution             # Solver settings
│   ├── controlDict            # Simulation control
│   └── simpleFoamDict         # SimpleFoam solver settings
├── logs/                       # Log files
├── cleanupMesh.sh             # Cleanup script for meshing
├── cleanupSimulation.sh       # Cleanup script for simulation
├── PROGRESS.md                # Progress tracking
└── README.md                  # This file
```

## Meshing Workflow

### Step 1: Extract Surface Features
```bash
surfaceFeatures
```

### Step 2: Decompose Mesh for Parallel Processing
```bash
decomposePar
```

### Step 3: Generate Mesh with SnappyHexMesh
```bash
mpirun -np 8 snappyHexMesh -parallel
```

### Step 4: Check Mesh Quality
```bash
mpirun -np 8 checkMesh -latestTime -parallel
```

### Step 5: Reconstruct Mesh
```bash
reconstructPar -latestTime
```

### Step 6: Final Mesh Check
```bash
checkMesh -latestTime
```

### Cleanup After Meshing
```bash
./cleanupMesh.sh
```

## Simulation Workflow

### Step 1: Run Simulation
```bash
simpleFoam
```

### Step 2: Monitor Results
```bash
foamMonitor -postProcess -time '100:' simpleFoam
```

### Cleanup After Simulation
```bash
./cleanupSimulation.sh
```

## Boundary Conditions

### Inlet
- Velocity: Fixed value (1 0 0) m/s
- Pressure: Zero gradient
- Turbulence: Fixed value (k=0.01, omega=1)

### Outlet
- Velocity: Zero gradient
- Pressure: Fixed value (0) Pa
- Turbulence: Zero gradient

### Wall
- Velocity: No slip
- Turbulence: Zero gradient

### World
- Velocity: Symmetry plane
- Turbulence: Zero gradient

## Solver Settings

### Solver
- Application: simpleFoam (incompressible, steady-state flow)

### Turbulence Model
- Model: kOmegaSST (SST k-omega)

### Fluid Properties
- Viscosity: 1e-05 Pa·s (water)
- Density: 1 kg/m³ (air)

## Mesh Quality Criteria

### Non-orthogonality
- Max: 35° (relaxed to 65° during layer addition)

### Skewness
- Max boundary: 2.0
- Max internal: 1.5

### Other Criteria
- Min volume: 1e-15
- Min area: 1e-30
- Min twist: 0.05

## Notes

- This case uses OpenFOAM.com version (cube-12)
- The mesh is generated using SnappyHexMesh with STL geometry files
- Boundary conditions are set for constant flow simulation
- Parallel processing is configured for 8 processors
- Cleanup scripts are provided for easy cleanup after meshing and simulation

## Troubleshooting

### Mesh Generation Issues
- Check blockMeshDict for vertex and block definitions
- Verify STL files are valid and properly scaled
- Review surfaceFeaturesDict for feature angle settings

### Simulation Issues
- Check mesh quality with checkMesh
- Verify boundary conditions match mesh patches
- Review fvSchemes and fvSolution for discretization settings

### Parallel Processing Issues
- Ensure decomposeParDict is properly configured
- Check that all processors have access to the case directory
- Verify MPI installation and configuration