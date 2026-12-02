# RoF_gazebo

## Installation

```
sudo apt install ros-humble-navigation2

sudo apt install ros-humble-nav2-bringup

sudo apt install ros-humble-turtlebot3-gazebo
```

## Running gazebo simulation

```
export GAZEBO_MODEL_PATH=$GAZEBO_MODEL_PATH:/opt/ros/humble/share/turtlebot3_gazebo/models

ros2 launch rof_gazebo t3_simulation_faps.launch.py
```
