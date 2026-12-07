# AGENTS.md — AI 에이전트 자동 설치 지침

사용자가 이 GitHub 저장소를 공유하며 "내 PC에 Chrome DevTools MCP 연결해줘"라고 요청하면 아래 순서대로 진행하세요.

1. 이 저장소가 Windows 환경이라면 `install.ps1`을 실행해 사용자의 AI 코딩 에이전트(Antigravity, Cursor, Claude Desktop, Claude Code, Gemini CLI)의 전역 MCP 설정 파일에 `chrome-devtools` 서버를 안전하게 병합합니다.
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -Target auto
   ```
2. 기존 설정 파일은 자동으로 `.bak.<timestamp>` 백업이 생성됩니다.
3. 설치 후 사용자에게 다음 2가지를 안내합니다:
   - Chrome 주소창에 `chrome://inspect/#remote-debugging` 입력 → `Allow remote debugging for this browser instance` 체크박스 활성화 (Chrome 보안 정책상 사용자가 직접 1회 허용해야 함)
   - 사용 중인 AI 에이전트(Antigravity / Cursor / Claude 등) 재시작 후 `list_pages` 등으로 연결 확인
4. 제거 요청 시 `uninstall.ps1`을 실행합니다.
