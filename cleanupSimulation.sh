#!/bin/bash
# Cleanup script for simulation process
# Removes processor folders and simulation files after simulation is complete

echo "Cleaning up simulation artifacts..."

# Remove processor folders
rm -rf processor*

# Remove simulation files from 0 directory
rm -f 0/U
rm -f 0/p
rm -f 0/k
rm -f 0/omega

# Remove log files
rm -f logs/*.log

# Remove case.foam and open.foam files
rm -f case.foam
rm -f open.foam

echo "Cleanup complete!"
echo "Remaining files:"
ls -la