[CmdletBinding()]
param(
    [string]$HomeOverride = "",
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$UserHome = if ($HomeOverride) { $HomeOverride } else { $env:USERPROFILE }
$AppDataDir = if ($HomeOverride) { Join-Path $HomeOverride "AppData\Roaming" } else { $env:APPDATA }

$paths = @(
    @{ Name = "Antigravity"; Path = Join-Path $UserHome ".gemini\config\mcp_config.json" },
    @{ Name = "Cursor"; Path = Join-Path $UserHome ".cursor\mcp.json" },
    @{ Name = "Claude Desktop"; Path = Join-Path $AppDataDir "Claude\claude_desktop_config.json" },
    @{ Name = "Claude Code"; Path = Join-Path $UserHome ".claude.json" },
    @{ Name = "Gemini CLI"; Path = Join-Path $UserHome ".gemini\settings.json" }
)

Write-Host "==========================================================" -ForegroundColor Yellow
Write-Host "  Chrome DevTools MCP 원클릭 제거기" -ForegroundColor Yellow
Write-Host "==========================================================" -ForegroundColor Yellow

$removedCount = 0
foreach ($item in $paths) {
    if (-not (Test-Path $item.Path)) { continue }
    $raw = Get-Content -Path $item.Path -Raw -Encoding UTF8
    if ([string]::IsNullOrWhiteSpace($raw)) { continue }

    $parsed = $raw | ConvertFrom-Json
    if (-not ($parsed.PSObject.Properties.Name -contains "mcpServers")) { continue }
    if ($null -eq $parsed.mcpServers) { continue }
    if (-not ($parsed.mcpServers.PSObject.Properties.Name -contains "chrome-devtools")) { continue }

    Write-Host "- $($item.Name): chrome-devtools 항목 제거 중 ($($item.Path))" -ForegroundColor White
    if (-not $DryRun) {
        $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
        Copy-Item -Path $item.Path -Destination "$($item.Path).bak.$stamp" -Force

        $root = [ordered]@{}
        foreach ($prop in $parsed.PSObject.Properties) {
            if ($prop.Name -eq "mcpServers") {
                $servers = [ordered]@{}
                foreach ($sp in $prop.Value.PSObject.Properties) {
                    if ($sp.Name -ne "chrome-devtools") {
                        $servers[$sp.Name] = $sp.Value
                    }
                }
                $root["mcpServers"] = $servers
            } else {
                $root[$prop.Name] = $prop.Value
            }
        }

        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText($item.Path, (($root | ConvertTo-Json -Depth 12) + "`n"), $utf8NoBom)
    }
    $removedCount++
}

if ($removedCount -eq 0) {
    Write-Host "제거할 chrome-devtools 설정을 찾지 못했습니다." -ForegroundColor DarkGray
} else {
    Write-Host ""
    Write-Host "[완료] 총 $removedCount 개 설정 파일에서 chrome-devtools를 제거했습니다." -ForegroundColor Green
    Write-Host "Chrome의 chrome://inspect/#remote-debugging 체크박스도 필요 시 해제해 주세요." -ForegroundColor DarkGray
}
