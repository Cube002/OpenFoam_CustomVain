#!/bin/bash
# Simulation run script for OpenFOAM case

echo "Starting simulation..."

# Run simpleFoam solver
simpleFoam 2>&1 | tee logs/solver.log

if [ $? -eq 0 ]; then
    echo "Simulation completed successfully!"
    echo "Results are in the '0' directory and time directories."
else
    echo "Simulation failed. Check logs/solver.log for details."
    exit 1
fi