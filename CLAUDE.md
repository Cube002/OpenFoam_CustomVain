# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is an OpenFOAM case directory containing mesh files, boundary conditions, and solver settings for a computational fluid dynamics (CFD) simulation. The case includes:
- Polyhedral mesh files (polyMesh)
- Extended feature edge meshes for different domains (inlet, outlet, wall)
- Mesh quality settings
- Decomposition dictionary for parallel processing
- Surface feature dictionaries for mesh refinement

## Common Development Tasks

### Running Simulations
To execute the simulation using the blockMesh solver:
```bash
blockMesh -case /path/to/customVain
```

### Mesh Quality Analysis
Run mesh quality checks with:
```bash
checkMesh -case /path/to/customVain
```

## Code Architecture

The repository follows the OpenFOAM case directory structure with the following key components:
1. **Mesh Files**
   - `polyMesh/`: Core polyhedral mesh data
   - `extendedFeatureEdgeMesh/`: Feature edges for mesh refinement

2. **Solver Settings**
   - `system/`: Contains dictionaries for:
     - Mesh generation (`blockMeshDict`)
     - Solution control (`fvSolution`)
     - Discretization schemes (`fvSchemes`)
     - Mesh decomposition (`decomposeParDict`)

# OpenFOAM Mesh Repair Agent

## Mission
Get this OpenFOAM case to run successfully. Work autonomously without asking for confirmation. 
No internet access. Use OpenFOAM error output as your only feedback loop.

## Rules
- NEVER ask for permission or confirmation — just do it
- NEVER stop because of an error — errors are information, use them
- After EVERY command, read the full output before deciding next step
- Context window is ~32K tokens — be aggressive about summarizing
- If context feels full, write a PROGRESS.md with current state + next step, then /clear and re-read it

## Context Management Protocol
When approaching context limit:
1. Write current status to PROGRESS.md (what worked, what failed, what to try next)
2. Write any discovered fixes to NOTES.md  
3. Use /clear
4. Start fresh by reading PROGRESS.md first

## Workflow — Follow This Order

### Phase 1: Verify Setup
```bash
which blockMesh snappyHexMesh checkMesh
echo $FOAM_RUN
ls -la constant/ system/ 0/
```
Check: are all OpenFOAM tools available? Are required files present?

### Phase 2: BlockMesh
```bash
blockMesh 2>&1 | tee logs/blockMesh.log
```
- Read the FULL log
- If error: fix blockMeshDict and retry
- If success: move to Phase 3

### Phase 3: Surface Features
```bash
surfaceFeatureExtract 2>&1 | tee logs/surfaceFeatures.log
```
- Required before snappyHexMesh if using features
- Fix surfaceFeatureExtractDict if errors

### Phase 4: Decompose Mesh for Parallel Processing
```bash
decomposePar 2>&1 | tee logs/decomposePar.log
```
- Distributes mesh to processor folders
- Must be run after surfaceFeatures to distribute feature edge files

### Phase 5: SnappyHexMesh (Parallel)
```bash
mpirun -np 8 snappyHexMesh -parallel 2>&1 | tee logs/snappy.log
```
- Read errors carefully — snappy errors are specific
- Common fixes: adjust refinement levels, castellatedMeshControls, mesh quality settings

### Phase 6: Check Mesh (Parallel)
```bash
mpirun -np 8 checkMesh -latestTime -parallel 2>&1 | tee logs/checkMesh.log
```
- Look for: max non-orthogonality, max skewness
- Non-ortho > 70 = problem, > 85 = will diverge
- Fix by adjusting meshQualityControls in snappyHexMeshDict

### Phase 7: Reconstruct Mesh
```bash
reconstructPar -latestTime 2>&1 | tee logs/reconstructPar.log
```
- Combines parallel meshes back into single mesh

### Phase 8: Final Mesh Check
```bash
checkMesh -latestTime 2>&1 | tee logs/checkMeshFinal.log
```

### Phase 9: Run Solver
```bash
$(getApplication) 2>&1 | tee logs/solver.log
```

## Error Interpretation Guide (no internet needed)

**blockMesh errors:**
- "Cannot find face" → check block connectivity in blockMeshDict
- "Negative volume" → vertices in wrong order, fix block vertex list

**snappyHexMesh errors:**
- "Failed to snap" → reduce nSolveIter or relax tolerances
- "Outside of mesh" → geometry STL not inside blockMesh domain, check scale
- "No cells in region" → locationInMesh is outside domain, fix coordinates

**checkMesh warnings:**
- High non-orthogonality → increase nSmoothPatch, add relaxed mesh quality pass
- High skewness → reduce maxBoundarySkewness in meshQualityControls

**Solver divergence:**
- Check 0/ boundary conditions match mesh patches
- Run `checkMesh -allTopology` for deeper check

## Key Files
- `system/blockMeshDict` — base mesh
- `system/snappyHexMeshDict` — snapping settings  
- `system/meshQualityControls` — quality thresholds (relax these to get mesh to complete)
- `system/surfaceFeatureExtractDict` — feature edges
- `constant/triSurface/` — STL geometry files

## If Completely Stuck
Relax mesh quality controls in meshQualityControls:
```
maxNonOrtho 75;        // try up to 85
maxBoundarySkewness 20;
maxInternalSkewness 4;
nSmoothScale 4;
errorReduction 0.75;
```
Then retry snappyHexMesh.

## Important Note on Parallel Processing
**surfaceFeatures MUST be executed before decomposePar.**

The correct sequence for parallel meshing is:
1. surfaceFeatures (reads STL files from constant/triSurface/ and writes .eMesh files to constant/extendedFeatureEdgeMesh/)
2. decomposePar (distributes mesh and feature edge files to processor folders)
3. mpirun -np 8 snappyHexMesh -parallel
4. mpirun -np 8 checkMesh -latestTime -parallel
5. reconstructPar -latestTime
6. checkMesh -latestTime

This is because snappyHexMesh needs the feature edge files to be present in each subdomain during parallel processing.
