# Chrome DevTools MCP 원클릭 설치기 (Windows)

Google 공식 [`chrome-devtools-mcp`](https://github.com/ChromeDevTools/chrome-devtools-mcp)를 **Antigravity · Cursor · Claude Desktop · Claude Code · Gemini CLI**에 **`install.bat` 더블클릭 한 번**으로 전역 연결해 주는 Windows 오픈소스 설치기입니다.

기본 `--autoConnect` 옵션이 포함되어 있어, 빈 테스트 창이 아니라 **내가 평소 쓰던 실제 Chrome 창**에 AI 에이전트가 직접 붙어 아래 작업을 스스로 수행할 수 있습니다.

- 크롬 확장 프로그램 리로드·팝업 실행·Service Worker 디버깅 (`--categoryExtensions` 기본 포함)
- 콘솔 에러(소스맵 스택 트레이스) 및 네트워크(403/500) 응답 자동 확인
- 성능(LCP) 트레이스 기록 및 메모리 누수 분석
- 클릭·입력·화면 검증 자동화

---

## 가장 쉬운 설치 방법 (2가지 중 택 1)

### 방법 1: `install.bat` 더블클릭 (직접 설치)
1. 이 저장소를 ZIP으로 다운로드해 압축을 풉니다.
2. **`install.bat`을 더블클릭**하고 `1`(자동 감지)을 누릅니다.
   - 기존 설정 파일은 자동으로 `.bak` 백업 후 안전하게 병합됩니다.
   - 확장 프로그램 테스트 옵션(`--categoryExtensions`)과 Google 사용 통계·CrUX 전송 비활성화 옵션(`--no-usage-statistics --no-performance-crux`)이 기본 적용됩니다.
3. 설치가 끝나면 클립보드에 자동 복사된 주소를 Chrome 주소창에 `Ctrl+V` 합니다:
   ```text
   chrome://inspect/#remote-debugging
   ```
4. **`Allow remote debugging for this browser instance`** 체크박스를 켜고, 사용 중인 AI 에이전트를 재시작하면 끝입니다.

### 방법 2: AI 에이전트에게 설치 맡기기 (`AGENTS.md` 포함)
Antigravity, Claude Code, Cursor, Codex 채팅창에 이 GitHub 주소를 붙여넣고 아래처럼 말하면 됩니다.

> `"이 GitHub 저장소 보고 내 PC에 Chrome DevTools MCP 연결해줘"`

---

## 지원 에이전트 및 자동 등록 경로

| AI 에이전트 | 설정 파일 경로 |
| :--- | :--- |
| **Antigravity** | `%USERPROFILE%\.gemini\config\mcp_config.json` |
| **Cursor** | `%USERPROFILE%\.cursor\mcp.json` |
| **Claude Desktop** | `%APPDATA%\Claude\claude_desktop_config.json` |
| **Claude Code** | `%USERPROFILE%\.claude.json` |
| **Gemini CLI** | `%USERPROFILE%\.gemini\settings.json` |

---

## 제거 방법 (원복)
- **`uninstall.bat`**을 더블클릭하면 등록된 `chrome-devtools` 항목만 깔끔하게 제거합니다. (제거 전 `.bak` 자동 백업)

## 실전 활용 & 프로필 분리 팁

- **Performance Trace 적극 활용**: 콘솔 에러 확인뿐 아니라, 페이지 리로드 한 번으로 **네트워크 워터폴 + LCP(최대 콘텐츠풀 페인트) 원인**을 함께 기록해 AI 에이전트에 넘기면 성능 병목 분석 속도가 크게 빨라집니다.
- **디버깅 전용 Chrome 프로필 분리 권장**: 평소 로그인해 두는 메인 Chrome 프로필과 겹치면 세션·쿠키가 꼬이거나 민감한 탭이 노출될 수 있습니다. Chrome 우측 상단 프로필 메뉴에서 **AI 디버깅 전용 프로필**을 하나 따로 만들어 `chrome://inspect/#remote-debugging`을 켜두고 사용하시는 것을 권장합니다.

## 필수 요구사항 및 보안 주의사항
- **요구사항**: Windows 10/11, Node.js (LTS 권장), Google Chrome
- **보안 주의**: Chrome 원격 디버깅을 켜면 연결된 AI 에이전트가 열린 탭의 내용을 읽고 조작할 수 있습니다. 금융·민감한 개인정보 탭은 별도 프로필로 분리해서 사용하시고, 사용하지 않을 때는 `chrome://inspect/#remote-debugging` 체크를 해제해 두세요.

---

## English Summary

One-click Windows installer for Google's official [`chrome-devtools-mcp`](https://github.com/ChromeDevTools/chrome-devtools-mcp) with `--autoConnect`, `--categoryExtensions`, `--no-usage-statistics`, and `--no-performance-crux`.

1. Download this repository and double-click **`install.bat`** (auto-detects Antigravity, Cursor, Claude Desktop, Claude Code, and Gemini CLI; automatically backs up existing JSON configs before merging).
2. Paste `chrome://inspect/#remote-debugging` into Chrome (auto-copied to clipboard) and enable **Allow remote debugging for this browser instance**.
3. Restart your AI coding agent. Run **`uninstall.bat`** anytime to cleanly remove the entry.

## License
MIT License — free to use, modify, and redistribute.
