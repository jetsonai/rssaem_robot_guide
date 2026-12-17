#!/usr/bin/env bash
# 학생 운동 실습 — 운동 판정 (로봇 카메라 → yolo26n-pose → 운동 에이전트 STUDENT 모드 → 서버)
#   처음 운동: RSSAEM_EXERCISE=squat|curl|jumping_jack (웹 버튼으로 바꿀 수 있음)
#   기록: 기본 꺼짐(학생 얼굴 사진 저장 안 함). 개발 시험 때만 RSSAEM_HEALTH_LOG=1
set -e
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
VENV="${RSSAEM_HEALTH_VENV:-$HOME/venvs/healthcare}"
if [[ -f "$VENV/bin/activate" ]]; then
  # shellcheck disable=SC1091
  source "$VENV/bin/activate"
else
  echo "[알림] 가상환경 $VENV 이 없어 시스템 python3 를 씁니다."
fi
PY="$(command -v python || command -v python3)"
cd "$ROOT/rssaem_exercise"
MODEL="${RSSAEM_HEALTH_MODEL:-$ROOT/rssaem_exercise/yolo26n-pose.pt}"
LOGARGS=()
if [[ "${RSSAEM_HEALTH_LOG:-0}" == "1" ]]; then
  LOGDIR="$ROOT/logs/$(date +%Y%m%d_%H%M%S)"
  LOGARGS=(--log-dir "$LOGDIR")
  echo "디버깅 기록: $LOGDIR (카메라 사진·관절이 저장됨. 시험 후 판정 프로그램을 끈 다음 폴더 삭제)"
fi
echo "[학생 운동] 판정 시작: 운동=${RSSAEM_EXERCISE:-squat}, 목표 6회, 입력 크기 ${RSSAEM_HEALTH_IMGSZ:-640}"
exec env -u PYTHONPATH "$PY" pose_runner.py --exercise-mode STUDENT --exercise "${RSSAEM_EXERCISE:-squat}" \
  --bridge ws://127.0.0.1:9090 --control http://127.0.0.1:8300 --model "$MODEL" \
  --imgsz "${RSSAEM_HEALTH_IMGSZ:-640}" "${LOGARGS[@]}" ${RSSAEM_HEALTH_DEVICE:+--device "$RSSAEM_HEALTH_DEVICE"}
