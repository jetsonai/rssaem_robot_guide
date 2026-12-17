#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
#  학생 운동 실습 한 번에 켜기 (robot_track 버전 로봇용)
#    bash ~/exercise_class/scripts/start_exercise_class.sh
#  켜는 순서: ① 로봇 bringup(모터·LiDAR) ② 카메라 ③ rosbridge(9090)
#            ④ LED·회전 효과 ⑤ 서버·웹(8300) ⑥ 운동 판정
#  끄기: 이 터미널에서 Ctrl+C (이 스크립트가 켠 것을 모두 끈다)
#  기록: /tmp/exercise_class_logs/<시각>/*.log
#  선택:
#    RSSAEM_EXERCISE=squat|curl|jumping_jack  처음 운동 (웹 버튼으로 바꿀 수 있음)
#    RSSAEM_NO_BRINGUP=1   bringup 을 따로 켰을 때
#    RSSAEM_FX_DANCE=false 완료 시 회전 끄기
# ─────────────────────────────────────────────────────────────
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ -n "${CONDA_PREFIX:-}" ]]; then echo "conda deactivate 후 다시 실행하세요." >&2; exit 1; fi
if pgrep -f kj_lane_test >/dev/null || pgrep -f camera_comp_pub >/dev/null; then
  echo "트랙 주행 프로그램이 켜져 있습니다. 먼저 끄고 다시 실행하세요 (카메라·LED 충돌)." >&2; exit 1
fi
LOG="/tmp/exercise_class_logs/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$LOG"
PIDS=()
start() {   # start <이름> <명령>
  echo "[시작] $1   (기록: $LOG/$1.log)"
  setsid bash -c "$2" >"$LOG/$1.log" 2>&1 &
  PIDS+=($!)
}
cleanup() {
  trap - EXIT INT TERM
  echo; echo "[종료] 켰던 프로그램을 끕니다..."
  for p in "${PIDS[@]}"; do kill -INT -- -"$p" 2>/dev/null; done
  sleep 2
  for p in "${PIDS[@]}"; do kill -- -"$p" 2>/dev/null; done
  echo "[종료] 완료"
}
trap cleanup EXIT INT TERM

ROSENV="source /opt/ros/humble/setup.bash; [[ -f \$HOME/rssaem_ws/install/setup.bash ]] && source \$HOME/rssaem_ws/install/setup.bash; export ROS_DOMAIN_ID=\${ROS_DOMAIN_ID:-4}; export ROS_LOCALHOST_ONLY=0"

# ① bringup (모터·LiDAR). 이미 켜져 있으면 건너뛴다.
if [[ "${RSSAEM_NO_BRINGUP:-0}" != "1" ]] && ! pgrep -f rssaem_ros >/dev/null; then
  if [[ -z "${RSSAEM_MODEL:-}" || -z "${LDS_MODEL:-}" ]]; then
    echo "RSSAEM_MODEL / LDS_MODEL 환경변수가 없습니다. 로봇 기본 터미널(.bashrc 설정된 창)에서 실행하세요." >&2; exit 1
  fi
  start bringup "$ROSENV; exec ros2 launch rssaem_bringup rssaem.launch.py"
  sleep 5
else
  echo "[건너뜀] bringup (이미 켜져 있음 또는 RSSAEM_NO_BRINGUP=1)"
fi

# ② 카메라
start camera "exec bash '$ROOT/scripts/start_camera.sh'"
sleep 3

# ③ rosbridge (9090). 원격조종 웹 등으로 이미 켜져 있으면 그대로 쓴다.
if ss -ltn 2>/dev/null | grep -q ':9090 '; then
  echo "[건너뜀] rosbridge (9090 이미 사용 중)"
else
  start rosbridge "exec bash '$ROOT/scripts/start_rosbridge_only.sh'"
  sleep 4
fi

# ④ LED·회전 효과
start robot_fx "exec bash '$ROOT/scripts/start_robot_fx.sh'"

# ⑤ 서버·웹 (8300)
start server "exec bash '$ROOT/scripts/start_student_server.sh'"
sleep 4

IP="$(hostname -I 2>/dev/null | awk '{print $1}')"
echo
echo "══════════════════════════════════════════════"
echo "  학생 화면:  http://${IP:-<로봇 IP>}:8300/"
echo "  (로봇 모니터에서는 http://127.0.0.1:8300/)"
echo "  끄기: Ctrl+C"
echo "══════════════════════════════════════════════"
echo

# ⑥ 운동 판정 (이 터미널에 기록이 보인다)
bash "$ROOT/scripts/start_student_exercise.sh"
