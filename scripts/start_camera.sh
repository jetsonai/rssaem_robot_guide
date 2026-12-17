#!/usr/bin/env bash
# 운동 실습용 카메라 (640x480 → /camera/image_raw/compressed). 빌드 없이 실행한다.
# 트랙 주행(kj_drive)과 동시에 켜지 않는다 (카메라는 한 프로그램만 쓸 수 있음).
set -e
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ -n "${CONDA_PREFIX:-}" ]]; then echo "conda deactivate 후 다시 실행하세요." >&2; exit 1; fi
source /opt/ros/humble/setup.bash
export ROS_DOMAIN_ID="${ROS_DOMAIN_ID:-4}"
export ROS_LOCALHOST_ONLY=0
exec python3 "$ROOT/robot_nodes/camera_pub.py"
