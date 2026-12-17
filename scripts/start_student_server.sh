#!/usr/bin/env bash
# 학생 운동 실습 — 서버 + 웹 화면 (포트 8300). 로봇 Orin Nano 에서 실행한다.
# 웹: http://<로봇 IP>:8300/   (로봇에 모니터를 연결했다면 http://127.0.0.1:8300/)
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
if ! "$PY" -c "import fastapi, uvicorn, pydantic" 2>/dev/null; then
  echo "fastapi/uvicorn 이 없습니다. 한 번만 실행하세요: $PY -m pip install -r $ROOT/rssaem_control/requirements.txt" >&2
  exit 1
fi
cd "$ROOT/rssaem_control"
echo "[학생 운동] 서버 시작: http://<로봇 IP>:8300/"
exec env -u PYTHONPATH "$PY" healthcare_server.py --host 0.0.0.0 --port 8300 \
  --ros ws://127.0.0.1:9090 --web-dir "$ROOT/web"
