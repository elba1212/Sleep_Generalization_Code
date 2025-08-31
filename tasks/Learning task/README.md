# Learning Faces Task - MATLAB Implementation

This repository contains MATLAB code for implementing a reinforcemret learning task using morphed faces. The task is designed to associate different face morphs with rewards and punishments through trial-and-error learning.

## Overview

The Learning Faces Task is a behavioral paradigm where participants are presented with pairs faces out of three original faces and must learn which face is associated with positive reward, negative punishment, or neutral outcome. The task includes both behavioral and MRI-compatible versions, with support for eye-tracking and training sessions.

## Project Structure

```
Learning task Matlab/
├── LearningFaces3.m              # Main behavioral task function
├── MRI_LearningFaces3.m          # MRI-compatible version with timing controls
├── TrainingLearningTask3.m       # Training session implementation
├── MRITrainingLearningTask3.m    # MRI-compatible training
├── locN.m                        # Location configuration for stimuli
├── stimuli_and_log/
│   ├── Log/                      # Data logging directory
│   └── Stimuli/
│       ├── morphs_ella/          # Morphed face stimuli
│       │   ├── morphs men/       # Male face morphs
│       │   ├── morphs women/     # Female face morphs
│       │   └── training/         # Training stimuli
│       ├── pairs/                # Stimulus pair configurations
│       └── text/                 # Instruction images
└── README.md                     # This file
```

## Main Functions

### LearningFaces3.m
The core behavioral task function that implements the face learning paradigm.

**Key Features:**
- Presents pairs of faces to participants
- Implements reward/punishment learning through feedback
- Records response times, choices, and accuracy
- Supports configurable reward probabilities and magnitudes
- Includes helpless trials where no optimal choice exists

**Input Parameters:**
- `originals`: Source faces for creating morphs
- `pairs`: Matrix of stimulus pairs to present
- `instructions`: Instruction image file
- `numOfTrials`: Number of experimental trials
- `N`: Number of stimuli per trial (default: 2)
- `ProbabilityOfReward`: Learning probability (0-1, default: 1)
- `RewardMagnitude`: Points gained/lost per trial (default: 10)
- `feedback`: Enable/disable feedback (default: 1)
- `randomValue`: Randomize face-reward associations
- `flipText`: Fix Hebrew text orientation issues

**Output:**
- `log`: Comprehensive struct containing trial-by-trial data
- `accumWinnings`: Total accumulated reward

### MRI_LearningFaces3.m
MRI-compatible version with precise timing controls and scanner synchronization.

**Additional Features:**
- Scanner trigger synchronization
- Eye-tracking support
- Precise frame timing for fMRI studies
- Session management for multiple runs

### TrainingLearningTask3.m
Training session implementation to familiarize participants with the task.

**Features:**
- Simplified 6-trial training session
- Clear feedback on correct/incorrect responses
- Cumulative score display
- Escape key functionality

## Stimuli Organization

The stimuli are organized in the `stimuli_and_log/Stimuli/` directory:

- **Original Faces**: Base faces used for creating morphs
- **Morphed Faces**: Generated morphs between original faces
- **Training Stimuli**: Simplified stimuli for training sessions
- **Instructions**: Visual instructions for participants

## Data Output

The task generates comprehensive behavioral data including:

- **Response Times**: Trial-by-trial response latencies
- **Choices**: Participant selections (left/right)
- **Accuracy**: Correct vs. incorrect responses
- **Rewards**: Points earned/lost per trial
- **Spatial Locations**: Stimulus positions on screen
- **Helpless Trials**: Trials with no optimal choice
- **Error Tracking**: Wrong key presses and slow responses

## Requirements

- MATLAB (tested with R2018b and later)
- Psychtoolbox for stimulus presentation
- Image Processing Toolbox for image handling
- Statistics and Machine Learning Toolbox (for some analyses)

## Usage

1. **Setup**: Ensure all dependencies are installed and paths are configured
2. **Stimuli**: Place face stimuli in the appropriate directories
3. **Configuration**: Set parameters for your experimental design
4. **Run**: Execute the main function with your desired parameters

### Example Usage

```matlab
% Basic behavioral task
[log, totalWinnings] = LearningFaces3(originals, pairs, 'instructions.jpg', 100);

% MRI version with eye-tracking
[log, totalWinnings] = MRI_LearningFaces3('men', originals, pairs, 'instructions.jpg', 100, 0, 2, 1, 10, 1, 1, 0, 1, 1, 1, 100, 1);
```

## File Descriptions

- **locN.m**: Configures spatial locations for stimulus presentation
- **Log/**: Directory for storing experimental data
- **Stimuli/**: Contains all visual stimuli and instructions

## Notes

- The task supports Hebrew text with orientation correction
- Includes comprehensive error handling and logging
- Designed for both behavioral and neuroimaging studies
- Supports multiple experimental sessions with accumulated rewards

## Citation

If you use this code in your research, please cite the appropriate publications and acknowledge the original authors: https://doi.org/10.1101/2025.08.18.670780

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
