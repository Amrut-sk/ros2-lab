# 🚗 rof_ex3: Jetbot robot control (Exercise 3)

`C++` · `rclcpp` · `nav_msgs` · `sensor_msgs` · `tf2` · **Status: homework done · AprilTag part waiting on course files**

Control nodes for a differential-drive **Jetbot** in Gazebo (worlds and models in [`rof_gazebo`](../rof_gazebo)).

| Node | What it does | Status |
|---|---|---|
| `advanced_robot_control` | Drives the homework course autonomously and measures the position and width of every box | ✅ **Done** (homework) |
| `simple_robot_control` | Gets the robot pose from an AprilTag via TF, drives 1 m forward, then stops | ⏸ Course-provided; waiting on `apriltag_ros` |

## advanced_robot_control: autonomous box inspection

The robot starts in the top-left corner of `jetbot_homework.world`, drives along the wall, turns right, and drives
past a row of four load carriers until it stops in front of the far wall. It uses **only odometry and two
single-beam range sensors** (one facing forward, one facing left).

```mermaid
stateDiagram-v2
    direction LR
    [*] --> DriveToWall
    DriveToWall --> TurnRight: front laser below 0.8 m
    TurnRight --> DriveAlongBoxes: heading reaches -90°
    DriveAlongBoxes --> Stopped: front laser below 0.8 m
    Stopped --> [*]
```

**Driving** (`setpoint_callback`, runs at 10 Hz): a state machine with three flags. The turn uses proportional control
on the heading error (clamped between 0.2 and 1.0 rad/s, so it neither stalls nor overshoots), and while driving
along the boxes a second proportional term keeps the robot parallel to them.

**Measuring** (`laser_side_callback`, runs at 30 Hz): a two-state edge detector on the side laser.

```mermaid
stateDiagram-v2
    direction LR
    Gap --> PassingBox: side laser below 1.5 m, remember start y
    PassingBox --> PassingBox: add reading to the x average
    PassingBox --> Gap: side laser out of range, report box
```

- **Width** = how far the robot travelled (in y) between "box starts" and "box ends".
- **Centre y** = midpoint of those two positions, corrected for the laser being mounted 0.25 m ahead of the robot centre.
- **Centre x** = robot x + measured distance to the box face (averaged over all readings) + half the box depth.

### Results

| Box | Measured centre (x, y) | Width | Ground truth (world file) |
|---|---|---|---|
| 1 | 4.90, 0.70 m | 1.00 m | 4.9, 0.7 · 1.0 m ✅ |
| 2 | 4.90, −1.06 m | 0.80 m | 4.9, −1.06 · 0.8 m ✅ |
| 3 | 4.90, −2.20 m | 1.00 m | 4.9, −2.2 · 1.0 m ✅ |
| 4 | 4.89, −4.50 m | 0.80 m | 4.9, −4.5 · 0.8 m ✅ |

The first run already had exact widths but two systematic errors, both found by comparing against the world file:

| Problem | Cause | Fix |
|---|---|---|
| Every y was +0.25 m off | The side laser sits 0.25 m ahead of the point odometry reports, so it reaches each box edge earlier | Subtract the mounting offset (`sensor_offset_`) |
| Box 3's x was 0.18 m off | x came from a single reading taken right at a box edge, after the narrowest gap (0.24 m) | Average every reading while passing the box |

## Run

```bash
# homework
gazebo --verbose ~/ros2_ws/src/rof_gazebo/worlds/jetbot_homework.world
ros2 run rof_ex3 advanced_robot_control
```

Expected output:

```
[advanced_robot_control]: Reached first position, turning right
[advanced_robot_control]: Turn done, driving along the boxes
[advanced_robot_control]: Box found: centre x = 4.90 m, y = 0.70 m, width = 1.00 m
[advanced_robot_control]: Box found: centre x = 4.90 m, y = -1.06 m, width = 0.80 m
[advanced_robot_control]: Box found: centre x = 4.90 m, y = -2.20 m, width = 1.00 m
[advanced_robot_control]: Box found: centre x = 4.89 m, y = -4.50 m, width = 0.80 m
[advanced_robot_control]: Destination reached
```

```bash
# AprilTag part (once apriltag_ros is in src/)
gazebo --verbose ~/ros2_ws/src/rof_gazebo/worlds/jetbot_demo.world
ros2 launch apriltag_ros tag_36h11_all.launch.py
ros2 run rof_ex3 simple_robot_control

# drive manually:
ros2 run teleop_twist_keyboard teleop_twist_keyboard --ros-args -r cmd_vel:=/jetbot/cmd_vel
```

## What I learned

- **Odometry:** position comes straight from `/jetbot/odom`; heading comes from converting its quaternion to yaw
  (`tf2::Matrix3x3::getRPY`).
- **Sensor readings need filtering:** values outside the sensor's valid range mean "nothing measured", and a stale
  reading can be as dangerous as a bad one (the front distance is reset after the turn for that reason).
- **State machines** keep multi-phase robot behaviour readable: one flag per finished phase, one `else if` per phase.
- **Proportional control:** steer by an amount proportional to the error, with limits so it neither stalls nor overshoots.
- **Where a sensor is mounted matters.** Odometry reports the robot's centre, not the sensor's position.
- **Average instead of trusting one reading.** A single sample at an edge can be far off; many samples barely move.
- Robot topics are namespaced (`/jetbot/cmd_vel`, not `/cmd_vel`); `ros2 topic list` first, assumptions second.
- Declaring a dependency (`tf2_geometry_msgs`) in both `package.xml` and `CMakeLists.txt`; the header alone isn't enough.

## Credits

The package structure, `simple_robot_control`, the homework skeleton (empty callbacks and member variables) and the
worlds are course-provided (FAPS, FAU Erlangen-Nürnberg). I implemented `advanced_robot_control` with AI
pair-programming help (Claude), then ran, tested and debugged it in simulation, including the two accuracy fixes above.

[← Back to overview](../../README.md)
