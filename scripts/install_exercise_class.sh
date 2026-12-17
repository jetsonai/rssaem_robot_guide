#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
#  학생 운동 실습 설치 점검 (로봇마다 한 번)
#    bash ~/exercise_class/scripts/install_exercise_class.sh
#  - 있는 것은 그대로 두고, 없는 파이썬 패키지만 pip --user 로 설치한다.
#  - torch / torchvision / ultralytics 는 설치하거나 바꾸지 않는다 (젯슨 전용 버전이 깨질 수 있음).
#  - apt 가 필요한 항목은 명령만 알려 준다 (sudo 비밀번호 필요).
# ─────────────────────────────────────────────────────────────
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ -n "${CONDA_PREFIX:-}" ]]; then echo "conda deactivate 후 다시 실행하세요." >&2; exit 1; fi
PY=python3
OK=0; WARN=0
ok()   { echo "  [OK]   $1"; }
bad()  { echo "  [없음] $1"; WARN=$((WARN+1)); }
has()  { $PY -c "import $1" >/dev/null 2>&1; }

echo "== 1. ROS 2 Humble"
if [[ -f /opt/ros/humble/setup.bash ]]; then ok "/opt/ros/humble"; else bad "ROS 2 Humble 이 없습니다 (이 로봇에서는 실습 불가)"; fi
source /opt/ros/humble/setup.bash 2>/dev/null
if ros2 pkg prefix rosbridge_server >/dev/null 2>&1; then ok "rosbridge_server"
else bad "rosbridge_server → 설치: sudo apt install -y ros-humble-rosbridge-server"; fi
if [[ -f "$HOME/rssaem_ws/install/setup.bash" ]]; then
  source "$HOME/rssaem_ws/install/setup.bash"
  if ros2 pkg prefix rssaem_bringup >/dev/null 2>&1; then ok "rssaem_bringup (~/rssaem_ws)"; else bad "rssaem_bringup 이 빌드되어 있지 않습니다 (~/rssaem_ws 에서 colcon build)"; fi
else
  bad "~/rssaem_ws/install 이 없습니다 (로봇 기본 패키지 빌드 필요)"
fi
[[ -n "${RSSAEM_MODEL:-}" && -n "${LDS_MODEL:-}" ]] && ok "RSSAEM_MODEL=$RSSAEM_MODEL, LDS_MODEL=$LDS_MODEL" \
  || bad "RSSAEM_MODEL / LDS_MODEL 환경변수 없음 (로봇 기본 터미널에서 실행했는지 확인, ~/.bashrc)"

echo "== 2. AI (설치하지 않고 확인만)"
if has torch; then
  CUDA=$($PY -c "import torch; print(torch.cuda.is_available())" 2>/dev/null)
  [[ "$CUDA" == "True" ]] && ok "torch (GPU 사용 가능)" || bad "torch 는 있으나 GPU 를 못 씁니다 (느려도 동작은 함)"
else bad "torch 없음 → 젯슨용 torch 설치 필요 (트랙 주행이 되는 로봇이면 이미 있음)"; fi
if has ultralytics; then ok "ultralytics $($PY -c 'import ultralytics; print(ultralytics.__version__)' 2>/dev/null)"
else bad "ultralytics 없음 → 직접 설치: pip3 install --user 'ultralytics>=8.4.0' (torch 를 바꾸려 하면 중단)"; fi
[[ -f "$ROOT/rssaem_exercise/yolo26n-pose.pt" ]] && ok "자세 모델 yolo26n-pose.pt" || bad "rssaem_exercise/yolo26n-pose.pt 파일 없음"
has cv2 && ok "opencv (cv2)" || bad "opencv 없음 (트랙 주행이 되는 로봇이면 이미 있음)"
has numpy && ok "numpy" || bad "numpy 없음"

echo "== 3. 서버·연결 패키지 (없으면 설치)"
NEED=()
has websocket || NEED+=("websocket-client>=1.6")
has fastapi   || NEED+=("fastapi>=0.110")
has uvicorn   || NEED+=("uvicorn>=0.29")
has requests  || NEED+=("requests")
PYD=$($PY -c "import pydantic; print(pydantic.VERSION.split('.')[0])" 2>/dev/null)
[[ "$PYD" == "2" ]] || NEED+=("pydantic>=2.6")
if (( ${#NEED[@]} )); then
  echo "  설치: ${NEED[*]}"
  if $PY -m pip install --user "${NEED[@]}"; then ok "설치 완료"; else bad "pip 설치 실패 (인터넷 연결 확인)"; fi
fi
$PY -c "import websocket, fastapi, uvicorn, pydantic, requests" 2>/dev/null && ok "websocket-client · fastapi · uvicorn · pydantic · requests" \
  || bad "서버 패키지 확인 실패 → pip3 install --user websocket-client fastapi uvicorn 'pydantic>=2.6' requests"

echo "== 4. LED (없어도 실습은 됨, LED 만 꺼짐)"
if $PY -c "import board, neopixel_spi" >/dev/null 2>&1; then ok "neopixel_spi (LED)"
else bad "LED 라이브러리 없음 → pip3 install --user adafruit-circuitpython-neopixel-spi (트랙 주행 LED 가 켜지는 로봇이면 이미 있음)"; fi
$PY -c "import adafruit_led_animation" >/dev/null 2>&1 && ok "무지개 효과 라이브러리" \
  || echo "  [선택] 무지개 효과: pip3 install --user adafruit-circuitpython-led-animation (없으면 단색으로 대신함)"

echo "== 5. 카메라"
if [[ -e /dev/video0 ]] || ls /dev/nvhost* >/dev/null 2>&1; then ok "카메라 장치 확인"; else bad "카메라 장치를 찾지 못했습니다"; fi

echo
if (( WARN == 0 )); then echo "모두 준비되었습니다. 시작: bash ~/exercise_class/scripts/start_exercise_class.sh"
else echo "[없음] 항목 ${WARN}개를 확인하세요. 설치 후 이 스크립트를 다시 실행하면 됩니다."; fi
