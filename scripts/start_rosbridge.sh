#!/usr/bin/env bash
set -e
if [[ -n "${CONDA_PREFIX:-}" ]]; then
  echo "이 터미널은 ROS용입니다. conda deactivate 후 다시 실행하세요." >&2
  exit 1
fi
if [[ ! -f "$HOME/rssaem_ws/install/setup.bash" ]]; then
  echo "~/rssaem_ws 에서 roscontrol을 빌드하고 다시 실행하세요 (README 참고)." >&2
  exit 1
fi
source /opt/ros/humble/setup.bash
source "$HOME/rssaem_ws/install/setup.bash"
#export ROS_DOMAIN_ID=4
export ROS_LOCALHOST_ONLY=0
exec ros2 launch roscontrol roscontrol_web.launch.py ssl:=false rosbridge_port:=9090
