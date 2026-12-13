// Copyright 2016 Open Source Robotics Foundation, Inc.
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

#include "jetbot_gazebo/advanced_robot_control.h"

using namespace std::chrono_literals;

void AdvancedRobotControl::odom_callback(
    const nav_msgs::msg::Odometry::SharedPtr msg)
{
  // Read out the current position (x, y) and quaternion (x, y, z, w),
  // convert the quaternion to Euler-angle (roll, pitch, yaw)
  // read out the current_theta from yaw
 
  current_x_pos_ = msg->pose.pose.position.x;
  current_y_pos_ = msg->pose.pose.position.y;

  tf2::Quaternion q(msg->pose.pose.orientation.x, msg->pose.pose.orientation.y,
                    msg->pose.pose.orientation.z, msg->pose.pose.orientation.w);
  double roll, pitch, yaw;
  tf2::Matrix3x3(q).getRPY(roll, pitch, yaw);
  current_theta_ = yaw;
}

void AdvancedRobotControl::laser_front_callback(
    const sensor_msgs::msg::Range::SharedPtr msg)
{
  // If current measured value is within the measuring range of the sensor
  // save in variable
  if (msg->range > msg->min_range && msg->range < msg->max_range) {
  current_distance_front_ = msg->range;
}
}

void AdvancedRobotControl::laser_side_callback(
    const sensor_msgs::msg::Range::SharedPtr msg)
{
  // If current measured value is within the measuring range of the sensor
  // save in variable
  if (msg->range > msg->min_range && msg->range < msg->max_range) {
    current_distance_side_ = msg->range;
  }

  // Only measure boxes while driving down past them (after the turn).
  // Before that, the side laser sees the walls and would report them as boxes.
  if (!rotated_ || reached_final_position_) {
    return;
  }

  // If the measured value is above 10m or outside the measuring range,
  // no object was detected in front of the sensor
  // Use it as an indicator that the end of a box has been reached
  if (msg->range >= msg->max_range || std::isinf(msg->range)) {
    // If we were passing a box, it just ended: report it
    if (object_trigger_) {
      double width = std::abs(current_y_pos_ - object_start_pos_);
      // Midpoint of the robot positions, shifted by where the laser actually sits
      // (driving in -y, the laser is 0.25 m further along -y than the robot centre)
      double centre_y = (current_y_pos_ + object_start_pos_) / 2.0 - sensor_offset_;
      // Average front-face position over all readings, plus half the box depth (1.2 m)
      double centre_x = face_x_sum_ / face_x_count_ + 0.6;
      RCLCPP_INFO(this->get_logger(),
          "Box found: centre x = %.2f m, y = %.2f m, width = %.2f m",
          centre_x, centre_y, width);
      object_trigger_ = false;
    }
    space_trigger_ = true;
  }
  // If the measured value falls below a value of 1.5m, an object was
  // in front of the sensor is detected Used as an indicator that the beginning
  // of a box has been reached
  else if (space_trigger_ && msg->range < 1.5) {
    object_trigger_ = true;
    space_trigger_ = false;
    object_start_pos_ = current_y_pos_;
    face_x_sum_ = current_x_pos_ + msg->range;  // start a fresh average
    face_x_count_ = 1;
  }
  // While passing a box, keep adding readings to the average
  else if (object_trigger_ && msg->range < 1.5) {
    face_x_sum_ += current_x_pos_ + msg->range;
    face_x_count_++;
  }
}

void AdvancedRobotControl::setpoint_callback()
{
    // Resetting the speeds causes the robot to decelerate if the
  // value is not overwritten again below
  geometry_msgs::msg::Twist vel_msg;

  const double target_theta = -M_PI / 2;  // facing -y, i.e. "down" the row of boxes
  const float stop_distance = 0.8f;       // how close we let the front laser get to a wall

  // As long as the minimum distance in the direction of travel
  // has not been undercut Travel forward at 0.5 m/s
  if (!reached_first_position_) {
    if (current_distance_front_ > stop_distance) {
      vel_msg.linear.x = 0.5;
    } else {
      reached_first_position_ = true;
      RCLCPP_INFO(this->get_logger(), "Reached first position, turning right");
    }
  }
  // If the first position has been reached and the robot has not yet rotated
  // a rotation speed is specified
  else if (!rotated_) {
    double angle_error = target_theta - current_theta_;
    if (std::abs(angle_error) > 0.02) {
      // Proportional control: turn fast when far away, slower when close.
      // Clamp so it never stalls (too slow) or overshoots badly (too fast).
      double turn_speed = 1.5 * angle_error;
      if (std::abs(turn_speed) < 0.2) {
        turn_speed = std::copysign(0.2, turn_speed);
      }
      if (std::abs(turn_speed) > 1.0) {
        turn_speed = std::copysign(1.0, turn_speed);
      }
      vel_msg.angular.z = turn_speed;
    } else {
      rotated_ = true;
      // Forget the old front reading (it was the wall we just turned away from)
      current_distance_front_ = 100.0f;
      RCLCPP_INFO(this->get_logger(), "Turn done, driving along the boxes");
    }
  }
  // After the rotation a linear velocity is given to drive to the target point
  // additionally small rotations are compensated to drive parallel to the boxes
  else if (!reached_final_position_) {
    if (current_distance_front_ > stop_distance) {
      vel_msg.linear.x = 0.5;
      vel_msg.angular.z = 1.0 * (target_theta - current_theta_);
    }
    // At the target position the velocities are set to zero
    else {
      reached_final_position_ = true;
      RCLCPP_INFO(this->get_logger(), "Destination reached");
    }
  }  publisher_->publish(vel_msg);
}

AdvancedRobotControl::AdvancedRobotControl()
        : Node("advanced_robot_control"), count_(0)
{

  publisher_ =
      this->create_publisher<geometry_msgs::msg::Twist>("jetbot/cmd_vel", 10);

  odom_sub_ = this->create_subscription<nav_msgs::msg::Odometry>(
      "jetbot/odom", 1,
      std::bind(&AdvancedRobotControl::odom_callback, this,
                std::placeholders::_1));

  distance_side_sub_ = this->create_subscription<sensor_msgs::msg::Range>(
      "jetbot/laser_side", 1,
      std::bind(&AdvancedRobotControl::laser_side_callback, this,
                std::placeholders::_1));

  distance_front_sub_ = this->create_subscription<sensor_msgs::msg::Range>(
      "jetbot/laser_front", 1,
      std::bind(&AdvancedRobotControl::laser_front_callback, this,
                std::placeholders::_1));

  timer_ = this->create_wall_timer(
      100ms, std::bind(&AdvancedRobotControl::setpoint_callback, this));
}

int main(int argc, char *argv[])
{
  rclcpp::init(argc, argv);
  rclcpp::spin(std::make_shared<AdvancedRobotControl>());
  rclcpp::shutdown();
  return 0;
}
