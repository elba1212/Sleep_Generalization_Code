# Discrimination Analysis Pipeline

This folder contains MATLAB scripts for analyzing face generalization data from discrimination experiments. The pipeline processes behavioral data to create triangular representations of face discrimination patterns and analyzes changes across testing sessions.

## Overview

The analysis pipeline processes discrimination test data from participants who learned to associate faces with positive, negative, and neutral outcomes. The data is visualized as triangles where each vertex represents one of the three face types, and the interior shows discrimination patterns across morph continua.

## Script Descriptions

### Main Analysis Scripts

#### `discriminationAnalysisElla_light.m`
- **Purpose**: Main analysis script that processes individual subject data
- **Functionality**: 
  - Creates triangular representations of discrimination data
  - Fits polynomial surfaces to the data
  - Creates masks based on threshold criteria
  - Calculates differences between sessions
  - Generates visualizations
- **Output**: Individual subject triangles, fitted surfaces, and difference maps

#### `discriminationAnalysisElla_AveragedResults_light.m`
- **Purpose**: Processes averaged results across subjects
- **Functionality**:
  - Averages individual subject data
  - Creates group-level triangular representations
  - Analyzes group differences between sessions
- **Output**: Group-averaged triangles and difference maps

### Supporting Functions

#### `pathsAnalysis.m`
- **Purpose**: Sets up experiment-specific paths and parameters
- **Supported Experiments**: 'behavioral', 'behavioral2', 'MRI', 'EEG', 'all', 'Max', 'ichilov'
- **Sets**: data paths, figure paths, subject lists, and experiment parameters

#### `creatingTriangle.m`
- **Purpose**: Creates triangular representations from raw discrimination data
- **Input**: Subject discrimination test responses
- **Output**: Triangular matrices showing choice patterns for each face type

#### `fit_polinom.m`
- **Purpose**: Fits polynomial surfaces to triangular data
- **Functionality**: Interpolates between data points to create smooth surfaces
- **Output**: Fitted surface objects and goodness-of-fit statistics

#### `createFits.m`
- **Purpose**: Helper function for polynomial fitting
- **Functionality**: Sets up and executes surface fitting using MATLAB's fit function

#### `create_mask.m`
- **Purpose**: Creates threshold-based masks from fitted surfaces
- **Functionality**: Identifies regions above threshold for each face type
- **Output**: Binary masks showing high-discrimination regions

#### `creating_triangles_halfs_masks.m`
- **Purpose**: Creates masks for different halves of triangle vertices
- **Functionality**: Divides each vertex region into directional halves
- **Output**: Mask files for detailed vertex analysis

#### `TriangleSimmetry.m`
- **Purpose**: Tests for symmetry in triangular discrimination patterns
- **Functionality**: Performs statistical tests to check if triangles are symmetrical
- **Output**: Statistical test results and reordered data

#### `discriminationParametersForStatstics_alternative_pipeline.m`
- **Purpose**: Extracts parameters for statistical analysis
- **Functionality**: Prepares data for ANOVA and other statistical tests
- **Output**: CSV files for statistical software (JASP, etc.)

## Dependencies

### Required MATLAB Toolboxes
- **Mapping Toolbox**: For `changem` function
- **Statistics and Machine Learning Toolbox**: For statistical functions
- **Curve Fitting Toolbox**: For surface fitting functions


## File Structure

```
discriminaition analysis/
├── Main Scripts/
│   ├── discriminationAnalysisElla_light.m
│   ├── discriminationAnalysisElla_AveragedResults_light.m
│   └── discriminationParametersForStatstics_alternative_pipeline.m
├── Functions/
│   ├── pathsAnalysis.m
│   ├── creatingTriangle.m
│   ├── fit_polinom.m
│   ├── createFits.m
│   ├── create_mask.m
│   ├── creating_triangles_halfs_masks.m
│   └── TriangleSimmetry.m
├── Data Files/
│   ├── triangle_halfs.mat
│   ├── triangle_map.mat
│   └── rotating_triangle_map.mat
└── README.md
```

## Usage Instructions

### 1. Setup
1. Ensure all required MATLAB toolboxes are installed
2. Obtain missing components (see Missing Components section)
3. Set up your experiment parameters in `pathsAnalysis.m`

### 2. Data Preparation
1. Organize your discrimination test data in the expected format
2. Ensure subject log files are in the correct directory structure
3. Load required mapping files (`triangle_map.mat`, etc.)

### 3. Running Analysis
1. **Individual Analysis**: Run `discriminationAnalysisElla_light.m`
   - This will process all subjects and create individual visualizations
   - Results are saved in the specified data and figures directories

2. **Group Analysis**: Run `discriminationAnalysisElla_AveragedResults_light.m`
   - This will create group-averaged results
   - Requires individual analysis to be completed first

3. **Statistical Analysis**: Run `discriminationParametersForStatstics_alternative_pipeline.m`
   - This prepares data for statistical software
   - Outputs CSV files for further analysis

### 4. Output Interpretation
- **Triangles**: Show discrimination patterns for each face type
- **Fitted Surfaces**: Smooth interpolations of the data
- **Masks**: Highlight regions above discrimination thresholds
- **Difference Maps**: Show changes between learning sessions

## Experiment Types

The pipeline supports multiple experiment configurations:

- **MRI**: 3 sessions, 66 morphs, 6 repetitions
- **EEG**: 3 sessions, 66 morphs, 6 repetitions  
- **Behavioral**: 3 sessions, 66 morphs, 6 repetitions
- **Ichilov**: 2 sessions, 27 morphs, 8 repetitions
- **Behavioral2**: 2 sessions, 66 morphs, 6 repetitions


## License

MIT License

Copyright (c) 2024 Ella Bar

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE. 