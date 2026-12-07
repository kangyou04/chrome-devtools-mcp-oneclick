[CmdletBinding()]
param(
    [ValidateSet("menu", "auto", "all", "antigravity", "cursor", "claude-desktop", "claude-code", "gemini-cli")]
    [string]$Target = "menu",
    [switch]$NoAutoConnect,
    [switch]$NoExtensions,
    [switch]$SkipWarmup,
    [switch]$DryRun,
    [string]$HomeOverride = ""
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$UserHome = if ($HomeOverride) { $HomeOverride } else { $env:USERPROFILE }
$AppDataDir = if ($HomeOverride) { Join-Path $HomeOverride "AppData\Roaming" } else { $env:APPDATA }

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  Chrome DevTools MCP 원클릭 설치기 (Windows)" -ForegroundColor Cyan
Write-Host "  Antigravity / Cursor / Claude / Gemini CLI 지원" -ForegroundColor DarkCyan
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host ""

# 1. Check Node.js & npx
$nodeCmd = Get-Command node.exe -ErrorAction SilentlyContinue
$npxCmd = Get-Command npx.cmd -ErrorAction SilentlyContinue
if (-not $nodeCmd -or -not $npxCmd) {
    Write-Host "[오류] Node.js(npx)가 설치되어 있지 않습니다." -ForegroundColor Red
    Write-Host "https://nodejs.org 에서 LTS 버전을 설치한 뒤 다시 실행해 주세요." -ForegroundColor Yellow
    exit 1
}

$nodeVerRaw = (& $nodeCmd.Source -v).Trim()
Write-Host "[확인] Node.js: $nodeVerRaw" -ForegroundColor Green
Write-Host "[확인] npx 경로: $($npxCmd.Source)" -ForegroundColor Green

# 2. Define supported agent config targets
$targets = [ordered]@{
    "antigravity" = @{
        Name = "Antigravity"
        Path = Join-Path $UserHome ".gemini\config\mcp_config.json"
        DetectDir = Join-Path $UserHome ".gemini"
    }
    "cursor" = @{
        Name = "Cursor"
        Path = Join-Path $UserHome ".cursor\mcp.json"
        DetectDir = Join-Path $UserHome ".cursor"
    }
    "claude-desktop" = @{
        Name = "Claude Desktop"
        Path = Join-Path $AppDataDir "Claude\claude_desktop_config.json"
        DetectDir = Join-Path $AppDataDir "Claude"
    }
    "claude-code" = @{
        Name = "Claude Code"
        Path = Join-Path $UserHome ".claude.json"
        DetectDir = Join-Path $UserHome ".claude"
    }
    "gemini-cli" = @{
        Name = "Gemini CLI"
        Path = Join-Path $UserHome ".gemini\settings.json"
        DetectDir = Join-Path $UserHome ".gemini"
    }
}

$selectedKeys = @()
if ($Target -eq "menu") {
    Write-Host ""
    Write-Host "설치할 AI 에이전트를 선택하세요:" -ForegroundColor Yellow
    Write-Host "  1) 자동 감지 (이 PC에 설치된 에이전트 전부 자동 등록) [추천]"
    Write-Host "  2) Antigravity"
    Write-Host "  3) Cursor"
    Write-Host "  4) Claude Desktop"
    Write-Host "  5) Claude Code"
    Write-Host "  6) Gemini CLI"
    Write-Host "  7) 전체 강제 등록"
    $choice = Read-Host "번호 입력 (기본값 1)"
    if ([string]::IsNullOrWhiteSpace($choice)) { $choice = "1" }
    switch ($choice.Trim()) {
        "1" { $Target = "auto" }
        "2" { $Target = "antigravity" }
        "3" { $Target = "cursor" }
        "4" { $Target = "claude-desktop" }
        "5" { $Target = "claude-code" }
        "6" { $Target = "gemini-cli" }
        "7" { $Target = "all" }
        default {
            Write-Host "[안내] 잘못된 번호입니다. 기본값(자동 감지)으로 진행합니다." -ForegroundColor Yellow
            $Target = "auto"
        }
    }
}

if ($Target -eq "all") {
    $selectedKeys = @($targets.Keys)
} elseif ($Target -eq "auto") {
    foreach ($k in $targets.Keys) {
        $t = $targets[$k]
        if ((Test-Path $t.Path) -or (Test-Path $t.DetectDir)) {
            $selectedKeys += $k
        }
    }
    if ($selectedKeys.Count -eq 0) {
        Write-Host "[안내] 설치된 에이전트 폴더를 찾지 못해 Antigravity 기본 경로로 등록합니다." -ForegroundColor Yellow
        $selectedKeys = @("antigravity")
    }
} else {
    $selectedKeys = @($Target)
}

# 3. Build chrome-devtools MCP entry
$mcpArgs = @("-y", "chrome-devtools-mcp@latest")
if (-not $NoAutoConnect) {
    $mcpArgs += "--autoConnect"
}
if (-not $NoExtensions) {
    $mcpArgs += "--categoryExtensions"
}
$mcpArgs += "--no-usage-statistics"
$mcpArgs += "--no-performance-crux"

$serverEntry = [ordered]@{
    command = $npxCmd.Source
    args = $mcpArgs
}

function Write-Utf8NoBom([string]$Path, [string]$Content) {
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

function Merge-McpJson([string]$ConfigPath, [hashtable]$Entry, [bool]$IsDryRun) {
    $parent = Split-Path -Parent $ConfigPath
    if (-not (Test-Path $parent)) {
        if (-not $IsDryRun) {
            New-Item -ItemType Directory -Path $parent -Force | Out-Null
        }
    }

    $root = [ordered]@{}
    if (Test-Path $ConfigPath) {
        $raw = Get-Content -Path $ConfigPath -Raw -Encoding UTF8
        if (-not [string]::IsNullOrWhiteSpace($raw)) {
            $parsed = $raw | ConvertFrom-Json
            foreach ($prop in $parsed.PSObject.Properties) {
                $root[$prop.Name] = $prop.Value
            }
        }
        if (-not $IsDryRun) {
            $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
            $bakPath = "$ConfigPath.bak.$stamp"
            Copy-Item -Path $ConfigPath -Destination $bakPath -Force
            Write-Host "  └ 기존 설정 백업: $bakPath" -ForegroundColor DarkGray
        }
    }

    $servers = [ordered]@{}
    if ($root.Contains("mcpServers") -and $null -ne $root["mcpServers"]) {
        foreach ($prop in $root["mcpServers"].PSObject.Properties) {
            $servers[$prop.Name] = $prop.Value
        }
    }
    $servers["chrome-devtools"] = $Entry
    $root["mcpServers"] = $servers

    $jsonOut = $root | ConvertTo-Json -Depth 12
    if ($IsDryRun) {
        Write-Host "  [DRY-RUN] 저장 예정: $ConfigPath" -ForegroundColor Magenta
    } else {
        Write-Utf8NoBom -Path $ConfigPath -Content ($jsonOut + "`n")
        # Validate JSON immediately
        $null = (Get-Content -Path $ConfigPath -Raw -Encoding UTF8) | ConvertFrom-Json
        Write-Host "  └ 저장 및 JSON 검증 완료: $ConfigPath" -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "[1/3] MCP 설정 파일 등록 중..." -ForegroundColor Cyan
foreach ($k in $selectedKeys) {
    $t = $targets[$k]
    Write-Host "- $($t.Name)" -ForegroundColor White
    Merge-McpJson -ConfigPath $t.Path -Entry $serverEntry -IsDryRun:$DryRun
}

# 4. Warm up npx cache
if (-not $SkipWarmup -and -not $DryRun) {
    Write-Host ""
    Write-Host "[2/3] chrome-devtools-mcp@latest 캐시 사전 설치 중 (최초 1회 10~20초)..." -ForegroundColor Cyan
    & $npxCmd.Source -y chrome-devtools-mcp@latest --version
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[경고] 캐시 워밍업 중 오류가 발생했지만 설정은 저장되었습니다. 네트워크 상태를 확인해 주세요." -ForegroundColor Yellow
    } else {
        Write-Host "[완료] 패키지 준비 완료!" -ForegroundColor Green
    }
} else {
    Write-Host ""
    Write-Host "[2/3] 캐시 워밍업 생략됨" -ForegroundColor DarkGray
}

# 5. Copy Chrome Remote Debugging URL for the final 1-click user step
Write-Host ""
Write-Host "[3/3] 마지막 1단계 안내 (Chrome 원격 디버깅 허용)" -ForegroundColor Cyan
$debugUrl = "chrome://inspect/#remote-debugging"
if (-not $DryRun) {
    try {
        Set-Clipboard -Value $debugUrl
        Write-Host "[복사됨] 클립보드에 '$debugUrl' 주소가 복사되었습니다!" -ForegroundColor Green
    } catch {}
}

Write-Host ""
Write-Host "==========================================================" -ForegroundColor Green
Write-Host "  설치 완료! 아래 2가지만 하시면 바로 연결됩니다:" -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green
Write-Host "  1. Chrome 주소창에 Ctrl+V ($debugUrl) 붙여넣기 후 Enter" -ForegroundColor White
Write-Host "  2. 'Allow remote debugging for this browser instance' 체크박스 ON" -ForegroundColor White
Write-Host "  3. 사용 중인 AI 에이전트(Antigravity/Cursor/Claude 등)를 재시작" -ForegroundColor White
Write-Host ""
Write-Host "  * 참고: 원격 디버깅을 켜면 AI가 열린 탭을 볼 수 있으니 민감한 탭은 분리하세요." -ForegroundColor DarkYellow
Write-Host "  * 제거하려면 uninstall.bat 을 실행하세요." -ForegroundColor DarkGray
