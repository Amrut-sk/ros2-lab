#include <chrono>
#include <cmath>
#include <memory>
#include <string>
#include <vector>

#include "geometry_msgs/msg/transform_stamped.hpp"
#include "rclcpp/rclcpp.hpp"
#include "tf2/LinearMath/Quaternion.h"
#include "tf2_ros/transform_broadcaster.h"

using namespace std::chrono_literals;

class SimpleTfBroadcaster : public rclcpp::Node
{
public:
  SimpleTfBroadcaster()
  : Node("my_tf_broadcaster"), angle_z_deg_(0.0)
  {
    tf_broadcaster_ = std::make_unique<tf2_ros::TransformBroadcaster>(*this);
    timer_ = this->create_wall_timer(
      100ms, std::bind(&SimpleTfBroadcaster::timer_callback, this));
  }

private:
  void timer_callback()
  {
    const auto now = this->get_clock()->now();
    tf2::Quaternion q;

    // world -> frame1: XYZ = (1, 1, 0), RPY = (0, 0, 0), static pose
    geometry_msgs::msg::TransformStamped t1;
    t1.header.stamp = now;
    t1.header.frame_id = "world";
    t1.child_frame_id = "frame1";
    t1.transform.translation.x = 1.0;
    t1.transform.translation.y = 1.0;
    t1.transform.translation.z = 0.0;
    q.setRPY(0.0, 0.0, 0.0);
    t1.transform.rotation.x = q.x();
    t1.transform.rotation.y = q.y();
    t1.transform.rotation.z = q.z();
    t1.transform.rotation.w = q.w();

    // frame1 -> frame2: XYZ = (0, 0, 1.5), yaw grows by 10 deg every 100 ms
    geometry_msgs::msg::TransformStamped t2;
    t2.header.stamp = now;
    t2.header.frame_id = "frame1";
    t2.child_frame_id = "frame2";
    t2.transform.translation.x = 0.0;
    t2.transform.translation.y = 0.0;
    t2.transform.translation.z = 1.5;
    q.setRPY(0.0, 0.0, angle_z_deg_ * M_PI / 180.0);
    t2.transform.rotation.x = q.x();
    t2.transform.rotation.y = q.y();
    t2.transform.rotation.z = q.z();
    t2.transform.rotation.w = q.w();

    tf_broadcaster_->sendTransform(std::vector<geometry_msgs::msg::TransformStamped>{t1, t2});

    // 10 degrees per tick, wrapped to [0, 360]
    angle_z_deg_ = std::fmod(angle_z_deg_ + 10.0, 360.0);
  }

  rclcpp::TimerBase::SharedPtr timer_;
  std::unique_ptr<tf2_ros::TransformBroadcaster> tf_broadcaster_;
  double angle_z_deg_;
};

int main(int argc, char * argv[])
{
  rclcpp::init(argc, argv);
  rclcpp::spin(std::make_shared<SimpleTfBroadcaster>());
  rclcpp::shutdown();
  return 0;
}
