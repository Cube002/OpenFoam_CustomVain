# Quick Start Guide

## Ready to Run!

Your OpenFOAM case is ready for simulation. Here's what you need to do:

## Run Simulation

```bash
./runSimulation.sh
```

This will:
1. Run the simpleFoam solver
2. Save results to logs/solver.log
3. Display progress and results

## What Happens Next

1. **Simulation**: The solver will compute the steady-state flow field
2. **Results**: Results will be saved in the 0/ directory and time directories
3. **Post-processing**: You can use OpenFOAM tools to analyze results

## Cleanup

After simulation:
```bash
./cleanupSimulation.sh
```

This will remove processor folders and simulation files, keeping only the 0/ directory.

## Files to Keep

- **0/** directory - Contains boundary conditions (MUST stay)
- **constant/** directory - Contains mesh and properties
- **system/** directory - Contains solver settings
- **logs/** directory - Contains log files

## Files to Delete

- **processor*/** directories - Can be deleted after meshing
- **case.foam** and **open.foam** - Can be deleted
- Mesh generation files - Can be deleted

## Troubleshooting

If you encounter issues:
1. Check logs/solver.log for detailed output
2. Verify boundary conditions in 0/ directory
3. Check mesh quality with checkMesh
4. Refer to README.md for detailed documentation

## Good Luck!

Your simulation is ready to run. Enjoy!