# 👁️ Practical computer vision with OpenCV (Exercise 5)

`Python` · `OpenCV` · `NumPy` · `Matplotlib` · **Status: in progress**

Basic image processing in plain Python (not a ROS package yet):

| Script | Topic |
|---|---|
| `image_processing.py` | BGR ↔ RGB, grayscale, binary thresholding on `robots.png` |
| `perspective_transformation.py` | Pick 4 corners of a sheet of paper in `paper.jpeg` and warp it to a flat top-down view |
| `*_solution.py` | Course reference solutions (I compare against them after my own attempt) |

```mermaid
flowchart LR
    I[Input image] --> G[Grayscale] --> T[Threshold] --> B[Binary mask]
    I --> P["4 corner points"] --> H["getPerspectiveTransform"] --> W[warpPerspective] --> O[Top-down view]
```

## Run

```bash
cd ~/ros2_ws/src/exercise-5-practical-application-of-cv
python3 image_processing.py
python3 perspective_transformation.py
```

Source images and solutions: FAPS, FAU Erlangen-Nürnberg (Robotics Frameworks, WS 2026/27).

[← Back to overview](../../README.md)
