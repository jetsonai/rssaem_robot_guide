#!/usr/bin/env bash
# 헬스케어 모드 — 운동 에이전트 (로봇 카메라 → yolo26n-pose → 운동 판정 → 제어 서버)
# 별도 가상환경에서 실행한다. 만드는 방법은 rssaem_exercise/README_HEALTHCARE.md 참고.
set -e
AGENT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
VENV="${RSSAEM_HEALTH_VENV:-$HOME/venvs/healthcare}"
if [[ ! -f "$VENV/bin/activate" ]]; then
  echo "가상환경이 없습니다: $VENV  (README_HEALTHCARE.md 의 1단계를 먼저 하세요)" >&2
  exit 1
fi
# shellcheck disable=SC1091
source "$VENV/bin/activate"
cd "$AGENT_ROOT/rssaem_exercise"
MODEL="${RSSAEM_HEALTH_MODEL:-$AGENT_ROOT/rssaem_exercise/yolo26n-pose.pt}"
echo "[헬스케어 모드] 운동 에이전트: rosbridge ws://127.0.0.1:9090 → 제어 서버 http://127.0.0.1:8300"
# 디버깅 기록: 기본으로 켠다. 끄려면 RSSAEM_HEALTH_LOG=0 bash scripts/start_healthcare_exercise.sh
LOGARGS=()
if [[ "${RSSAEM_HEALTH_LOG:-1}" != "0" ]]; then
  LOGDIR="$AGENT_ROOT/logs/$(date +%Y%m%d_%H%M%S)"
  LOGARGS=(--log-dir "$LOGDIR")
  echo "디버깅 기록: $LOGDIR (카메라 영상·관절이 저장됨, 시험 후 폴더 삭제)"
fi
exec env -u PYTHONPATH python pose_runner.py \
  --bridge ws://127.0.0.1:9090 --control http://127.0.0.1:8300 --model "$MODEL" "${LOGARGS[@]}" ${RSSAEM_HEALTH_DEVICE:+--device "$RSSAEM_HEALTH_DEVICE"}
