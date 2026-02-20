#!/bin/bash
# Cleanup script for meshing process
# Removes processor folders and mesh files after meshing is complete

echo "Cleaning up meshing artifacts..."

# Remove processor folders
rm -rf processor*

# Remove mesh files from constant directory
rm -rf constant/polyMesh

# Remove mesh files from system directory
rm -f system/blockMeshDict
rm -f system/snappyHexMeshDict
rm -f system/surfaceFeaturesDict
rm -f system/meshQualityDict
rm -f system/fvSchemes
rm -f system/fvSolution
rm -f system/controlDict
rm -f system/decomposeParDict
rm -f system/createBafflesDict

# Remove mesh files from 0 directory
rm -f 0/U
rm -f 0/p
rm -f 0/k
rm -f 0/omega

# Remove log files
rm -f logs/*.log

echo "Cleanup complete!"
echo "Remaining files:"
ls -la