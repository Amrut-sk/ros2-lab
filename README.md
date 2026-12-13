<div align="center">

# 🤖 ROS 2 Robotics Lab

**Hands-on robotics with ROS 2: from first nodes to simulated mobile robots and computer vision.**

![ROS 2 Humble](https://img.shields.io/badge/ROS_2-Humble-22314E?logo=ros&logoColor=white)
![C++](https://img.shields.io/badge/C++-17-00599C?logo=cplusplus&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.10-3776AB?logo=python&logoColor=white)
![Gazebo](https://img.shields.io/badge/Gazebo-Classic_11-F58113)
![OpenCV](https://img.shields.io/badge/OpenCV-4-5C3EE8?logo=opencv&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Ubuntu-22.04-E95420?logo=ubuntu&logoColor=white)
![License](https://img.shields.io/badge/License-Apache_2.0-blue)
[![colcon build](https://github.com/Amrut-sk/ros2-lab/actions/workflows/build.yml/badge.svg)](https://github.com/Amrut-sk/ros2-lab/actions/workflows/build.yml)

[Projects](#-projects--exercises) · [Skills](#-skills-demonstrated) · [Roadmap](#-learning-roadmap) · [Journal](#-journal) · [Run it](#-run-it-yourself)

</div>

---

## 👋 About this repo

This is my working ROS 2 workspace: everything I build while learning robotics software, kept in one place and
in a state where it **builds and runs**. It started with the *Robotics Frameworks* course at
**FAU Erlangen-Nürnberg (FAPS, WS 2026/27)** and grows with my own experiments and projects.

Every package has its own README explaining what it does, how to run it, and what I learned building it.

| | |
|---|---|
| **ROS packages** | 6 (4 written by me, 2 course-provided) |
| **Languages** | C++ (rclcpp), Python, ROS IDL, SDF/URDF |
| **Simulation** | Gazebo Classic 11 with a differential-drive Jetbot and a TurtleBot3 lab world |
| **Verified** | Full workspace build, topics, services, TF and a headless simulation drive test via [`verify_setup.sh`](verify_setup.sh) |

---

## 🧰 Skills demonstrated

| Area | What I've done | Where |
|---|---|---|
| **ROS 2 core** | Nodes, publishers, timers, services, custom interfaces | [`my_first_package`](src/my_first_package), [`my_cliserv_package`](src/my_cliserv_package) |
| **Interfaces** | Defined and generated a custom `.srv` with `rosidl` | [`my_cliserv_package_interfaces`](src/my_cliserv_package_interfaces) |
| **Coordinate frames** | TF2 broadcasting, quaternions from roll/pitch/yaw, time-varying transforms | [`my_tf_package`](src/my_tf_package) |
| **Mobile robot control** | Ran and studied the course's `cmd_vel` controller (TF lookups, range sensors); writing my own odometry + laser controller for the Ex 3 homework *(in progress)* | [`rof_ex3`](src/rof_ex3) |
| **Simulation** | Gazebo worlds, SDF models, diff-drive plugin, headless testing | [`rof_gazebo`](src/rof_gazebo), [`verify_setup.sh`](verify_setup.sh) |
| **Computer vision** | Colour spaces, thresholding, perspective transforms with OpenCV | [`exercise-5`](src/exercise-5-practical-application-of-cv) |
| **Tooling** | colcon, rosdep, `ros2` CLI introspection, RViz2, Bash automation | [`verify_setup.sh`](verify_setup.sh), [`scripts/`](scripts) |

---

## 🚀 Projects & exercises

### 🚗 Jetbot autonomous control: Gazebo simulation &nbsp; `in progress`

A small differential-drive robot in a simulated warehouse world. It localises itself from an
**AprilTag seen by a ceiling camera** and drives using its odometry and two range sensors.

```mermaid
flowchart LR
    subgraph Gazebo["Gazebo Classic"]
        J[Jetbot<br/>diff-drive]
        C[Ceiling camera]
    end
    C -- /ceiling_camera/image_raw --> A[apriltag_ros]
    A -- "TF: map → tag36h11:0" --> N[simple_robot_control]
    J -- /jetbot/laser_front --> N
    J -- /jetbot/odom --> N2[advanced_robot_control]
    J -- /jetbot/laser_side --> N2
    N -- /jetbot/cmd_vel --> J
    N2 -- /jetbot/cmd_vel --> J
```

- **simple_robot_control** *(course-provided)*: looks up the robot pose through TF and drives exactly 1 m, then stops.
- **advanced_robot_control** *(my homework, in progress)*: the goal is to drive along a row of boxes without
  collisions and measure each box's position and width from the side range sensor and odometry. I'm writing it
  myself, starting from the course's empty skeleton.

→ [`src/rof_ex3`](src/rof_ex3) · worlds and models in [`src/rof_gazebo`](src/rof_gazebo)

### 👁️ Practical computer vision with OpenCV &nbsp; `in progress`

Image processing pipeline basics: colour-space conversion, grayscale, binary thresholding, and a
**perspective transform** that turns a photo of a sheet of paper into a flat top-down scan.

→ [`src/exercise-5-practical-application-of-cv`](src/exercise-5-practical-application-of-cv)

### 🌐 TF2 frame broadcaster &nbsp; `done`

Publishes a small frame tree at 10 Hz, with one frame spinning around its parent. Visualised in RViz2.

```mermaid
flowchart TD
    W((world)) -- "translate (1, 1, 0)" --> F1((frame1))
    F1 -- "translate (0, 0, 1.5)<br/>yaw +10° every 100 ms" --> F2((frame2))
```

→ [`src/my_tf_package`](src/my_tf_package)

### 🔁 Service client and server with a custom interface &nbsp; `done`

A request/response pair built on my own `Add.srv` definition, the ROS 2 equivalent of an RPC call.

```mermaid
sequenceDiagram
    participant C as client_node
    participant S as server_node
    C->>S: /add_two_ints {a: 3, b: 4}
    S-->>C: {sum: 7}
```

→ [`src/my_cliserv_package`](src/my_cliserv_package) · [`src/my_cliserv_package_interfaces`](src/my_cliserv_package_interfaces)

### 📡 First publisher node &nbsp; `done`

The classic starting point: a timer-driven node publishing on a topic, written as a proper `rclcpp::Node` subclass.

→ [`src/my_first_package`](src/my_first_package)

---

## 🗺️ Learning roadmap

- [x] Workspace, packages, colcon build system
- [x] Topics: publishers and subscribers
- [x] Services and custom interfaces
- [x] TF2 coordinate frames
- [x] Gazebo simulation and robot teleoperation
- [ ] AprilTag localisation (`apriltag_ros`)
- [ ] Autonomous box detection and collision-free navigation (Ex 3 homework)
- [ ] Computer vision with OpenCV (Ex 5)
- [ ] Launch files and parameters for my own packages
- [ ] Actions
- [ ] Navigation2 (SLAM, path planning) with TurtleBot3
- [ ] A self-directed project combining perception and navigation

---

## 📓 Journal

| Date | Milestone |
|---|---|
| 2026‑12‑02 | Workspace published on GitHub; setup verification script passes with 0 failures, including a headless Gazebo drive test |
| 2026‑12‑02 | Started computer vision exercise (OpenCV) |
| 2026‑11‑03 | Services with a custom `Add.srv` interface and a TF2 broadcaster |
| 2026‑10‑29 | Gazebo Jetbot simulation running; robot driven via `/jetbot/cmd_vel` |
| 2026‑10‑15 | First ROS 2 package and publisher node |

## 📝 Notes

Short write-ups and cheat sheets I keep while learning:

- [ROS 2 core concepts cheat sheet](notes/2026-12-02-ros2-core-concepts.md)

---

## ▶️ Run it yourself

Requires Ubuntu 22.04 with ROS 2 Humble and Gazebo Classic 11.

```bash
git clone <this repo> ~/ros2_ws && cd ~/ros2_ws
rosdep install --from-paths src --ignore-src -y
colcon build --symlink-install
source install/setup.bash

ros2 run my_cliserv_package server_node &
ros2 run my_cliserv_package client_node 3 4     # → Sum: 7
```

Check the whole setup (environment, build, topics, services, TF, and optionally the simulation):

```bash
bash verify_setup.sh --sim
```

<details>
<summary><b>Repository layout</b></summary>

```
src/                 ROS 2 packages (each with its own README)
notes/               Learning notes, named YYYY-MM-DD-topic.md
verify_setup.sh      PASS/FAIL/WARN check of the full setup
scripts/sync.sh      Commit and push in one step
.github/workflows/   CI: colcon build + test in a ros:humble container
```

</details>

---

## 📄 License

My own code (`my_first_package`, `my_cliserv_package`, `my_cliserv_package_interfaces`, `my_tf_package`, notes,
scripts and docs) is licensed under the [Apache License 2.0](LICENSE).

**Course material is excluded** from that license and remains the property of its authors: `rof_gazebo`, `rof_ex3`
and the images and reference solutions in `exercise-5-practical-application-of-cv` are provided by the FAPS institute
at FAU Erlangen-Nürnberg for the Robotics Frameworks course.
