#!/usr/bin/env bash
# 헬스케어 모드 — 제어 서버 + 웹 화면 (긴급액션 모드와는 다른 프로그램, 다른 화면)
# conda 는 필요 없다. 운동 에이전트와 같은 가상환경(healthcare)을 쓴다.
set -e
AGENT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
VENV="${RSSAEM_HEALTH_VENV:-$HOME/venvs/healthcare}"
if [[ ! -f "$VENV/bin/activate" ]]; then
  echo "가상환경이 없습니다: $VENV" >&2
  exit 1
fi
# shellcheck disable=SC1091
source "$VENV/bin/activate"
if ! python -c "import fastapi, uvicorn, pydantic" 2>/dev/null; then
  echo "fastapi/uvicorn 이 없습니다. 이 가상환경에서 한 번만 실행하세요:" >&2
  echo "  pip install -r $AGENT_ROOT/rssaem_control/requirements.txt" >&2
  exit 1
fi
cd "$AGENT_ROOT/rssaem_control"
echo "[헬스케어 모드] 웹: http://<AGX IP>:8300/  (로봇 이동·긴급 대응 없음, 방송 함수는 비어 있음)"
exec env -u PYTHONPATH \
  python healthcare_server.py --host 0.0.0.0 --port 8300 \
  --ros ws://127.0.0.1:9090 --web-dir "$AGENT_ROOT/web"
