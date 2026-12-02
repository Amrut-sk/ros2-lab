# 🌐 my_tf_package: TF2 frame broadcaster

`C++` · `tf2_ros` · `geometry_msgs` · **Status: done**

`broadcaster_node` publishes a two-level frame tree at 10 Hz with a single `TransformBroadcaster`:

```mermaid
flowchart TD
    W((world)) -- "translation (1, 1, 0)<br/>no rotation" --> F1((frame1))
    F1 -- "translation (0, 0, 1.5)<br/>yaw +10° every 100 ms" --> F2((frame2))
```

## Run

```bash
ros2 run my_tf_package broadcaster_node
ros2 run tf2_ros tf2_echo world frame2           # live transform
ros2 run tf2_tools view_frames                   # writes frames.pdf
rviz2                                            # Fixed Frame: world, add a "TF" display
```

## What I learned

- TF2 keeps a time-stamped tree of frames; any node can ask "where is A relative to B at time t".
- Rotations are sent as quaternions; `tf2::Quaternion::setRPY` converts from roll/pitch/yaw (in radians).
- Sending both transforms in one `sendTransform` call with the same timestamp keeps the tree consistent.

[← Back to overview](../../README.md)
