#!/usr/bin/env bash
# 로봇 효과 노드 (LED 색·깜박임, 6회 완료 시 좌우 회전). 로봇 Orin Nano 에서 ROS 환경으로 실행한다.
#  - robot_track 버전 로봇은 모터가 /cmd_vel 을 받으므로 회전 명령을 /cmd_vel 로 보낸다.
#    (다른 버전 로봇에서 명령 선택·안전 필터를 쓸 때는 RSSAEM_FX_CMD_TOPIC=/cmd_agent_vel)
#  - LED 를 쓰는 다른 프로그램(트랙 주행, safety_indicator_node)과 동시에 켜지 않는다.
#  - 회전 끄기: RSSAEM_FX_DANCE=false bash scripts/start_robot_fx.sh
set -e
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ -n "${CONDA_PREFIX:-}" ]]; then echo "conda deactivate 후 다시 실행하세요." >&2; exit 1; fi
source /opt/ros/humble/setup.bash
[[ -f "$HOME/rssaem_ws/install/setup.bash" ]] && source "$HOME/rssaem_ws/install/setup.bash"
export ROS_DOMAIN_ID="${ROS_DOMAIN_ID:-4}"
export ROS_LOCALHOST_ONLY=0
cd "$ROOT/robot_fx"
exec python3 exercise_fx_node.py --ros-args -p dance:="${RSSAEM_FX_DANCE:-true}" -p cmd_topic:="${RSSAEM_FX_CMD_TOPIC:-/cmd_vel}"
