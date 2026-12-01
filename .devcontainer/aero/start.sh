#!/usr/bin/env bash
# Codespace 를 켤 때마다 실행: 비밀키 파일을 만들고 앱을 뒤에서 띄운다.
# 앱 기록은 /tmp/aero_streamlit.log 에 남는다.
cd "${CODESPACE_VSCODE_FOLDER:-$PWD}" || exit 1

# 1) Codespaces secrets(환경변수) → .streamlit/secrets.toml (git 제외 파일). 값은 화면에 출력하지 않는다
python - <<'PY'
import json, os
from pathlib import Path

names = ["GEMINI_API_KEY", "OPENSKY_CLIENT_ID", "OPENSKY_CLIENT_SECRET", "TAVILY_API_KEY", "SERPAPI_API_KEY"]
found = {n: os.environ[n] for n in names if os.environ.get(n)}
path = Path(".streamlit/secrets.toml")
if found:
    path.parent.mkdir(exist_ok=True)
    path.write_text("".join(f"{n} = {json.dumps(v)}\n" for n, v in found.items()), encoding="utf-8")
    path.chmod(0o600)
print("비밀키:", ", ".join(found) if found else "없음 (GitHub 설정 > Codespaces > Secrets 에 넣으면 다음 시작 때 반영)")
PY

# 2) _codespace_upload(모델·실시간 지도 대체 자료)를 올려 두었으면 준비 스크립트가 복사·연결하고 앱을 켠다
if [ -f _codespace_upload/setup_codespace.py ]; then
    python _codespace_upload/setup_codespace.py
    exit 0
fi

# 3) 없으면 앱만 실행 (이미 돌고 있으면 건너뜀). setsid 로 띄워 시작 명령이 끝나도 앱이 살아 있게 한다
if pgrep -f "streamlit run app.py" > /dev/null; then
    echo "앱이 이미 실행 중입니다 (포트 8501)"
else
    setsid nohup python -m streamlit run app.py --server.port 8501 --server.address 0.0.0.0 --server.headless true         --server.enableCORS false --server.enableXsrfProtection false > /tmp/aero_streamlit.log 2>&1 < /dev/null &
    echo "앱을 시작했습니다 (포트 8501, 기록 /tmp/aero_streamlit.log)"
fi
