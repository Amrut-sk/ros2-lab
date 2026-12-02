# ROS 2 core concepts cheat sheet

| Concept | What it is | CLI to poke at it |
|---|---|---|
| Node | A process that does one job | `ros2 node list`, `ros2 node info /name` |
| Topic | Many-to-many async stream of messages | `ros2 topic list`, `ros2 topic echo /topic`, `ros2 topic hz /topic` |
| Service | One-to-one request/response | `ros2 service list`, `ros2 service call /add_two_ints my_cliserv_package_interfaces/srv/Add "{a: 2, b: 3}"` |
| Action | Long-running goal with feedback + cancel | `ros2 action list`, `ros2 action send_goal ...` |
| Parameter | Per-node config value | `ros2 param list`, `ros2 param set /node name value` |
| TF2 | Tree of coordinate frames over time | `ros2 run tf2_tools view_frames`, `ros2 run tf2_ros tf2_echo world frame2` |

## Workspace loop

```bash
cd ~/ros2_ws
colcon build --symlink-install            # or: --packages-select <pkg>
source install/setup.bash
ros2 run <pkg> <executable>
```

## New package

```bash
cd ~/ros2_ws/src
ros2 pkg create --build-type ament_cmake --dependencies rclcpp std_msgs <name>    # C++
ros2 pkg create --build-type ament_python --dependencies rclpy std_msgs <name>    # Python
```

## Gotchas so far

- Forgetting `source install/setup.bash` in a new terminal → "package not found".
- Custom interfaces must live in an `ament_cmake` package, even if the nodes using them are Python.
- QoS mismatch between publisher and subscriber means silently no messages; check with `ros2 topic info -v`.
