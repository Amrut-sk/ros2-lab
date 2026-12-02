#!/usr/bin/env bash
# Verify the ROS 2 / Gazebo setup for the RoF course workspace.
#   bash verify_setup.sh          # environment + build + runtime checks
#   bash verify_setup.sh --sim    # also run a headless Gazebo jetbot drive test
# Prints PASS / FAIL / WARN per check and a summary. Exit code = number of FAILs.

WS="$HOME/ros2_ws"
SIM=0; [[ "${1:-}" == "--sim" ]] && SIM=1
PASS=0; FAIL=0; WARN=0
G=$'\e[32m'; R=$'\e[31m'; Y=$'\e[33m'; B=$'\e[1m'; N=$'\e[0m'
pass(){ echo "${G}PASS${N}  $*"; PASS=$((PASS+1)); }
fail(){ echo "${R}FAIL${N}  $*"; FAIL=$((FAIL+1)); }
warn(){ echo "${Y}WARN${N}  $*"; WARN=$((WARN+1)); }
section(){ echo; echo "${B}== $*${N}"; }

# isolate from other ROS traffic on the network
export ROS_DOMAIN_ID=$(( (RANDOM % 100) + 100 ))
PIDS=()
cleanup(){ for p in "${PIDS[@]}"; do kill "$p" 2>/dev/null; done; pkill -f "gzserver.*jetbot_demo" 2>/dev/null; }
trap cleanup EXIT

section "System"
. /etc/os-release
[[ "$VERSION_CODENAME" == "jammy" ]] && pass "Ubuntu 22.04 (jammy)" || fail "Expected Ubuntu jammy, got $VERSION_CODENAME"
[[ -f /opt/ros/humble/setup.bash ]] && pass "ROS 2 Humble installed" || fail "/opt/ros/humble/setup.bash missing"
dpkg -s ros-humble-desktop >/dev/null 2>&1 && pass "ros-humble-desktop installed" || warn "ros-humble-desktop not installed"
if command -v gazebo >/dev/null; then
  gv=$(gazebo --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
  [[ "$gv" == 11.* ]] && pass "Gazebo Classic $gv" || warn "Gazebo version '$gv' (expected 11.x)"
else fail "gazebo not on PATH"; fi
dpkg -s ros-humble-gazebo-ros-pkgs >/dev/null 2>&1 && pass "ros-humble-gazebo-ros-pkgs installed" || fail "ros-humble-gazebo-ros-pkgs missing"
command -v code >/dev/null && pass "VS Code: $(command -v code)" || warn "'code' not on PATH"

section "~/.bashrc"
RC="$HOME/.bashrc"
grep -qE '^\s*source /opt/ros/humble/setup.bash' "$RC" && pass "sources /opt/ros/humble/setup.bash" || fail "~/.bashrc does not source /opt/ros/humble/setup.bash"
grep -qE '^\s*source (~|\$HOME|/home/[^/]+)/ros2_ws/install/setup.bash' "$RC" && pass "sources ~/ros2_ws/install/setup.bash" || fail "~/.bashrc does not source ~/ros2_ws/install/setup.bash"
grep -qE '^\s*source /usr/share/gazebo/setup.(ba)?sh' "$RC" && pass "sources /usr/share/gazebo/setup.bash" || warn "~/.bashrc does not source /usr/share/gazebo/setup.bash"
grep -qE 'GAZEBO_MODEL_PATH=.*ros2_ws/src/rof_gazebo/models' "$RC" && pass "GAZEBO_MODEL_PATH includes rof_gazebo/models" || fail "GAZEBO_MODEL_PATH does not include ~/ros2_ws/src/rof_gazebo/models"
grep -nE '^\s*[^#].*/home/robot' "$RC" | while IFS= read -r l; do echo "${Y}WARN${N}  dead /home/robot reference: line $l"; done
grep -qE '^\s*[^#].*/home/robot' "$RC" && WARN=$((WARN+1))
while IFS= read -r line; do
  f=$(echo "$line" | sed -E 's/^\s*(source|\.)\s+//; s/\s.*$//'); f="${f/#\~/$HOME}"; f="${f//\$HOME/$HOME}"
  [[ -n "$f" && ! -e "$f" ]] && warn "~/.bashrc sources missing file: $f"
  [[ "$f" == "$HOME/test_ws/install/setup.bash" && -z "$(ls -A "$HOME/test_ws/src" 2>/dev/null)" ]] && warn "~/.bashrc sources ~/test_ws, which has an empty src/ (leftover test workspace)"
done < <(grep -E '^(source|\.)\s+' "$RC")   # top-level only; indented lines are usually inside an [ -f ] guard

section "Python / CV"
for m in cv2 numpy matplotlib; do
  python3 -c "import $m" 2>/dev/null && pass "python3 module $m" || fail "python3 module $m missing"
done
at=$(compgen -G "/usr/local/lib/libapriltag.so*" || compgen -G "/usr/lib/*/libapriltag.so*")
if [[ -n "$at" ]]; then pass "AprilTag C library installed ($(echo "$at" | head -1))"
else warn "AprilTag C library (libapriltag) not found"; fi

section "Workspace layout"
cd "$WS" || { fail "$WS missing"; exit 1; }
for d in build install log; do
  [[ -e "src/$d" ]] && warn "src/$d exists: colcon was run from src/ (build from ~/ros2_ws only)"
done
PKGS=(my_first_package my_tf_package my_cliserv_package_interfaces my_cliserv_package rof_gazebo rof_ex3)
for p in "${PKGS[@]}"; do [[ -f "src/$p/package.xml" ]] && pass "src/$p" || fail "src/$p/package.xml missing"; done
[[ -d src/exercise-5-practical-application-of-cv ]] && pass "exercise-5 folder present" || warn "exercise-5 folder missing"
for p in apriltag_msgs apriltag_ros; do
  find src -maxdepth 3 -name package.xml -path "*$p*" | grep -q . && pass "src contains $p" || warn "$p not in src/ yet (pending from StudOn)"
done
# symlink-install vs plain install mixing
if [[ -d install ]]; then
  links=$(find install -path '*/share/*/package.xml' -type l 2>/dev/null | wc -l)
  files=$(find install -path '*/share/*/package.xml' -type f 2>/dev/null | wc -l)
  if (( links > 0 && files > 0 )); then fail "install/ mixes symlink ($links) and copied ($files) packages; rm -rf build install log and rebuild"
  elif (( files > 0 )); then warn "install/ was built without --symlink-install"
  else pass "install/ consistently built with --symlink-install"; fi
fi

section "Build"
source /opt/ros/humble/setup.bash
if colcon build --symlink-install --event-handlers console_direct- > /tmp/verify_colcon_$$.log 2>&1; then
  pass "colcon build --symlink-install"
else
  fail "colcon build failed (log: /tmp/verify_colcon_$$.log)"; tail -20 /tmp/verify_colcon_$$.log
fi
source install/setup.bash
for p in "${PKGS[@]}"; do ros2 pkg prefix "$p" >/dev/null 2>&1 && pass "ros2 finds $p" || fail "ros2 cannot find $p"; done

section "Runtime"
if ros2 interface show my_cliserv_package_interfaces/srv/Add 2>/dev/null | grep -q 'int64 sum'; then pass "Add.srv interface"
else fail "Add.srv interface not available"; fi

timeout 15 ros2 run my_first_package my_node >/tmp/verify_pub_$$.log 2>&1 & PIDS+=($!)
if timeout 10 ros2 topic echo --once /topic std_msgs/msg/String 2>/dev/null | grep -q 'Hello, world'; then pass "my_node publishes on /topic"
else fail "no message from my_node on /topic"; fi

ros2 run my_cliserv_package server_node >/dev/null 2>&1 & PIDS+=($!)
out=$(timeout 15 ros2 run my_cliserv_package client_node 3 4 2>&1)
echo "$out" | grep -q 'Sum: 7' && pass "client_node 3 4 -> Sum: 7" || fail "service test: $out"

ros2 run my_tf_package broadcaster_node >/dev/null 2>&1 & PIDS+=($!)
tf=$(timeout 10 ros2 topic echo --once /tf tf2_msgs/msg/TFMessage 2>/dev/null)
if echo "$tf" | grep -q frame1 && echo "$tf" | grep -q frame2; then pass "broadcaster_node publishes world->frame1->frame2 on /tf"
else fail "TF frames frame1/frame2 not seen on /tf"; fi
cleanup; PIDS=()

if (( SIM )); then
  section "Simulation (headless)"
  WORLD="$WS/src/rof_gazebo/worlds/jetbot_demo.world"
  source /usr/share/gazebo/setup.bash
  export GAZEBO_MODEL_PATH="$GAZEBO_MODEL_PATH:$WS/src/rof_gazebo/models"
  gzserver --verbose "$WORLD" -s libgazebo_ros_init.so -s libgazebo_ros_factory.so >/tmp/verify_gz_$$.log 2>&1 & PIDS+=($!)
  ok=0; for _ in $(seq 30); do ros2 topic list 2>/dev/null | grep -q /jetbot/odom && { ok=1; break; }; sleep 1; done
  if (( ok )); then pass "gzserver up, /jetbot/odom available"
    x0=$(timeout 10 ros2 topic echo --once /jetbot/odom nav_msgs/msg/Odometry --field pose.pose.position.x 2>/dev/null | head -1)
    timeout 4 ros2 topic pub -r 10 /jetbot/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.3}}" >/dev/null 2>&1
    sleep 1
    x1=$(timeout 10 ros2 topic echo --once /jetbot/odom nav_msgs/msg/Odometry --field pose.pose.position.x 2>/dev/null | head -1)
    if [[ -n "$x0" && -n "$x1" ]] && python3 -c "import sys; sys.exit(0 if abs($x1-$x0)>0.1 else 1)"; then
      pass "jetbot drove via /jetbot/cmd_vel (x: $x0 -> $x1)"
    else fail "jetbot did not move (x: '$x0' -> '$x1'); log: /tmp/verify_gz_$$.log"; fi
    for t in /jetbot/laser_front /jetbot/laser_side /jetbot_camera/image_raw /clock; do
      ros2 topic list | grep -qx "$t" && pass "topic $t" || warn "topic $t missing"
    done
  else fail "gzserver did not publish /jetbot/odom within 30 s; log: /tmp/verify_gz_$$.log"; fi
fi

echo; echo "${B}Summary:${N} ${G}$PASS PASS${N}, ${R}$FAIL FAIL${N}, ${Y}$WARN WARN${N}"
exit $FAIL
