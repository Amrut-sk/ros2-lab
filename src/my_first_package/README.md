# 📡 my_first_package: first publisher node

`C++` · `rclcpp` · `topics` · `timers` · **Status: done**

A node that publishes `"Hello, world! <n>"` on `/topic` (`std_msgs/String`) every 500 ms.

```mermaid
flowchart LR
    T[wall timer<br/>500 ms] --> N[minimal_publisher]
    N -- /topic<br/>std_msgs/String --> E[ros2 topic echo]
```

## Run

```bash
ros2 run my_first_package my_node
ros2 topic echo /topic          # in a second terminal
```

Expected output:

```
[INFO] [minimal_publisher]: Publishing: 'Hello, world! 0'
[INFO] [minimal_publisher]: Publishing: 'Hello, world! 1'
```

## What I learned

- Structuring a node as an `rclcpp::Node` subclass, not a free function, so it scales to more publishers and timers.
- `create_wall_timer` + `std::bind` for periodic callbacks; the queue depth (10) is part of the QoS profile.
- The build/source loop: `colcon build`, then `source install/setup.bash` in every new terminal.

[← Back to overview](../../README.md)
