#!/usr/bin/env bash
# 학생 운동 실습 — 서버와 운동 판정을 터미널 하나에서 함께 실행 (Ctrl+C 로 둘 다 종료)
# 먼저 로봇 쪽이 켜져 있어야 한다: (1) ros2 launch rssaem_bringup rssaem.launch.py  (2) bash scripts/start_camera.sh
#                                (3) bash scripts/start_rosbridge_only.sh   — 한 번에 켜려면 start_exercise_class.sh
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
bash "$ROOT/scripts/start_student_server.sh" &
SERVER=$!
trap 'kill $SERVER 2>/dev/null' EXIT INT TERM
sleep 3
bash "$ROOT/scripts/start_student_exercise.sh"
