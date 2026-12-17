#!/usr/bin/env bash
# rosbridge(ws 9090)만 실행. 로봇 bringup 과 같은 ROS_DOMAIN_ID 를 쓴다.
set -e
source /opt/ros/humble/setup.bash
export ROS_DOMAIN_ID="${ROS_DOMAIN_ID:-4}"
export ROS_LOCALHOST_ONLY=0
exec ros2 launch rosbridge_server rosbridge_websocket_launch.xml port:=9090
