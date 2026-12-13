# ROS 2 workspace: FAU Robotics Frameworks (RoF), WS 2026/27

Workspace root: `~/ros2_ws` (also the git repo root; `build/ install/ log/` are gitignored).
Student exercise workspace plus own experiments and projects. The user is learning ROS 2: explain the *why*,
explain commands briefly, show expected output, and keep packages small and focused.

## Environment
- Ubuntu 22.04 (jammy), ROS 2 Humble (`ros-humble-desktop`), Gazebo Classic 11.10.2 (`gazebo`, `ros-humble-gazebo-ros-pkgs`).
- `~/.bashrc` sources `/opt/ros/humble/setup.bash`, `~/test_ws/install/setup.bash` (empty leftover workspace),
  `~/ros2_ws/install/setup.bash`, `/usr/share/gazebo/setup.bash` and appends `$HOME/ros2_ws/src/rof_gazebo/models`
  to `GAZEBO_MODEL_PATH`. Line 119 still has a dead `/home/robot/...` `GAZEBO_MODEL_PATH` export (harmless).
  (Course slides use `/home/robot/...` and a wrong `~/ros2_ws/src/install/setup.bash`; ignore those.)
- VS Code (tar.gz install) lives in `/opt/vscode`; `code` is symlinked into `/usr/local/bin`.
- AprilTag C library built from source and installed in `/usr/local/lib` (a copy also ships in `/opt/ros/humble`).
- `gh` 2.4 installed and logged in as Amrut-sk; remote `origin` = https://github.com/Amrut-sk/ros2-lab. Commits use the GitHub no-reply email.

## Build rules
- Always run `colcon build --symlink-install` from `~/ros2_ws`, never from `src/`.
- Never mix `--symlink-install` and plain `colcon build` in the same build/install dirs.
  If they were mixed or packages were moved: `rm -rf build install log`, then rebuild.
- After building, `source install/setup.bash` in every terminal that uses the packages.
- Run `ros2` commands in a terminal where ROS and the workspace are sourced.

## Packages in `src/`
- `my_first_package`: hello-world node `my_node` (exercise 1).
- `my_tf_package`: `broadcaster_node`, TF broadcaster (exercise 2, Task 1). Publishes `world -> frame1` at (1,1,0) and
  `frame1 -> frame2` at z=1.5 with yaw increasing 10 deg every 100 ms. Single `tf2_ros::TransformBroadcaster`.
- `my_cliserv_package_interfaces`: `srv/Add.srv` (`int64 a, int64 b --- int64 sum`).
- `my_cliserv_package`: `server_node` and `client_node` for service `/add_two_ints`. Test: `client_node 3 4` -> `Sum: 7`.
- `rof_gazebo`: course package with models, worlds (`jetbot_demo.world`, `jetbot_homework.world`), launch, urdf.
- `rof_ex3`: course package with `simple_robot_control` (uses TF `map` -> `tag36h11:0`, drives 1 m, reads laser)
  and `advanced_robot_control` (the user's homework implementation, built on the empty course skeleton from
  `~/Downloads/EU_03_Homework_Code/`; `tf2_geometry_msgs` dependency added so it builds). The course's full sample solution that originally shipped in
  `rof_ex3.zip` is in `~/ros2_ws_backups/rof_ex3_course_solution/`: do NOT copy from it or show it while the user does
  the homework; compare only after their own attempt, if they ask. `jetbot_homework.world` in `rof_gazebo` differs from
  the 2023 one in the homework zip (left as is).
- PENDING from the professor via StudOn: `apriltag_msgs`, `apriltag_ros`. Until they are in `src/`, AprilTag detection
  (`ros2 launch apriltag_ros tag_36h11_all.launch.py`) and a working `simple_robot_control` do not work.
- Not a ROS package: `src/exercise-5-practical-application-of-cv` (originally cloned from git.faps.uni-erlangen.de;
  its original `.git` is backed up in `~/ros2_ws_backups/`). Plain Python scripts (`image_processing.py`,
  `perspective_transformation.py` + `*_solution.py`). Needs python3-opencv, numpy, matplotlib (all installed).
  Run scripts from inside that folder.

## Simulation facts
- Start: `gazebo --verbose ~/ros2_ws/src/rof_gazebo/worlds/jetbot_demo.world` (Gazebo must not be paused).
- The jetbot listens on `/jetbot/cmd_vel` (NOT `/cmd_vel`) and publishes `/jetbot/odom`, `/jetbot/laser_front`,
  `/jetbot/laser_side`, `/jetbot_camera/image_raw`, `/ceiling_camera/image_raw`, `/clock`, `/tf` (frames `map`, `chassis`, wheels).
- `rqt_robot_steering` in Humble has a float/int bug (harmless traceback). Reliable alternative:
  `ros2 run teleop_twist_keyboard teleop_twist_keyboard --ros-args -r cmd_vel:=/jetbot/cmd_vel`
- If Gazebo shows a black window or crashes (VM/hybrid graphics): `export LIBGL_ALWAYS_SOFTWARE=1`.
- RViz command is `rviz2`. Fixed Frame must be a frame that exists (`world` for the TF exercise, `map` for the jetbot).

## Verification
`bash verify_setup.sh` (add `--sim` for a headless Gazebo drive test) prints PASS/FAIL/WARN for the whole setup;
exit code = number of FAILs. Last run 2026-12-12 (after system update, NVIDIA 595.112, RTX 5060 laptop GPU): 0 FAIL; WARNs only for the pending AprilTag ROS packages,
the dead `/home/robot` line and the leftover `~/test_ws`. Keep the script updated when the setup changes.

## Open items
1. Obtain `apriltag_msgs` and `apriltag_ros` from StudOn, put in `src/`, run
   `colcon build --symlink-install --packages-select apriltag_msgs apriltag_ros`, then do exercise 3 slides 27-33.
2. DONE 2026-12-13: Exercise 3 homework (`advanced_robot_control`). Drives `jetbot_homework.world` autonomously and
   reports all 4 boxes within 1 cm (x 4.9; y 0.7/-1.06/-2.2/-4.5; widths 1.0/0.8/1.0/0.8). Side laser is 0.25 m ahead
   of the odometry point (`sensor_offset_`); box x is averaged over all readings. Written with Claude's help; the README
   credits say so.
3. Exercise 5: work through the Python CV scripts (try before opening `*_solution.py`).
4. Optional `~/.bashrc` cleanup: remove the dead `/home/robot/...` line 119 and the `~/test_ws` source line (and the
   empty `~/test_ws` folder). Ask the user first.
5. GitHub: repo https://github.com/Amrut-sk/ros2-lab (public; description, topics, CI badge set).

## Workflow: local first, GitHub second
The user practises and tests everything locally; GitHub is the backup + public portfolio, updated only when work is ready.
- Work, build and test locally. Do not push half-done attempts.
- Commit locally at working save points (ask or offer; small, clear messages). Local commits are fine for in-progress work.
- Push only when the user says so, or offer to push when a task/milestone is done and working.
- Before pushing, update the README as below so the public page matches what is pushed.

The repo's README is the user's public portfolio for recruiters: no separate website. Keep it accurate, honest
about what is course-provided vs. own work, and pleasant to browse.

Before each push (new/edited package, exercise, project, note):
1. Root `README.md`: update the Skills table, the Projects section (status tag, short pitch, Mermaid diagram if it
   helps), the Learning roadmap checkboxes, the Journal (newest first, dates written with non-breaking hyphens U+2011 so they do not wrap), the Notes list and the package count.
2. New package: add a `README.md` in the same style as the existing ones (badge line with status, what it does,
   diagram, Run, expected output, "What I learned", back link) and a real `<description>` in `package.xml`.
3. Mermaid diagrams must render on GitHub: avoid unquoted `:` or `()` in edge labels.
4. Build-check touched packages: `colcon build --symlink-install --packages-select <pkg>` (from `~/ros2_ws`).
5. Commit with a clear message and push: `scripts/sync.sh "<message>"` (only when the user wants it pushed).

## Conventions
- New packages go in `src/`. Name them by topic (e.g. `nav2_playground`), not `my_*`.
- Notes: `notes/YYYY-MM-DD-topic.md`, first line `# Title`; link each from the README Notes section.
- License: Apache-2.0 (root `LICENSE`, unmodified text so GitHub detects it) for the user's own work only. New own
  packages get `<license>Apache-2.0</license>`; course packages keep their own license field and are listed as excluded
  in the README License section.
- Status tags in READMEs: `done`, `in progress`, `planned`.
- Never commit secrets or large binaries (>10 MB); use Git LFS if meshes grow.
- Ask before deleting anything outside `build/ install/ log/`.
- CI (`.github/workflows/build.yml`) runs `colcon test --ctest-args -LE linter`: the ament style linters fail on
  course code (64 findings on 2026-12-02), so they don't gate CI. Run `colcon test --packages-select <pkg>` locally to
  see lint findings for the user's own packages; fixing them (uncrustify/cpplint) is a good learning exercise.
