# 🚗 rof_ex3: Jetbot robot control (Exercise 3)

`C++` · `rclcpp` · `tf2_ros` · `nav_msgs` · `sensor_msgs` · **Status: in progress**

Control nodes for a differential-drive **Jetbot** in Gazebo (worlds and models in [`rof_gazebo`](../rof_gazebo)).
The package and `simple_robot_control` are course-provided; the `advanced_robot_control` homework is my work.

```mermaid
flowchart LR
    subgraph Gazebo
        J[Jetbot]
        C[Ceiling camera]
    end
    C -- image --> A[apriltag_ros]
    A -- "TF map → tag36h11:0" --> S[simple_robot_control]
    J -- /jetbot/laser_front --> S
    J -- "/jetbot/odom, /jetbot/laser_side" --> V[advanced_robot_control]
    S -- /jetbot/cmd_vel --> J
    V -- /jetbot/cmd_vel --> J
```

| Node | What it does | Status |
|---|---|---|
| `simple_robot_control` | Gets the robot pose from the AprilTag via TF, drives 1 m forward, then stops. Logs the front range sensor. | Waiting on `apriltag_ros` (from the course) |
| `advanced_robot_control` | Drives along a row of boxes without collisions; detects each box's position and width from the side range sensor and odometry. | Homework, in progress |

## Run

```bash
gazebo --verbose ~/ros2_ws/src/rof_gazebo/worlds/jetbot_demo.world
ros2 launch apriltag_ros tag_36h11_all.launch.py      # once apriltag_ros is in src/
ros2 run rof_ex3 simple_robot_control

# drive manually:
ros2 run teleop_twist_keyboard teleop_twist_keyboard --ros-args -r cmd_vel:=/jetbot/cmd_vel
```

## What I learned so far

- Robot topics are namespaced (`/jetbot/cmd_vel`, not `/cmd_vel`); `ros2 topic list` first, assumptions second.
- Using a `tf2_ros::Buffer` + `TransformListener` to look up poses, and handling `TransformException` when a frame isn't there yet.
- Converting odometry quaternions to yaw with `tf2::Matrix3x3::getRPY`.

[← Back to overview](../../README.md)
