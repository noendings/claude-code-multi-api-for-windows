# Claude Code Multi-API Router Setup Script
# Run: Right-click -> Run with PowerShell

param(
    [string]$RootPath = "D:\claude-api",
    [string]$DesktopPath = "$env:USERPROFILE\Desktop"
)

# Standard permissions list
$StandardPermissions = @(
    'Bash(where chrome)',
    'Bash(chrome:*)',
    'Bash(python *)',
    'Bash(gh repo:*)',
    'WebSearch',
    'WebFetch'
)

# API configurations
$ApiConfigs = @{
    "deepseek" = @{
        Name = "DeepSeek"
        BaseUrl = "https://api.deepseek.com/anthropic"
        Timeout = "30000"
        Models = @("deepseek-v4-pro[1m]", "deepseek-v4-flash")
        DefaultModel = "deepseek-v4-pro[1m]"
        DefaultSmallModel = "deepseek-v4-flash"
        DefaultSubagent = "deepseek-v4-flash"
    }
    "jdcloud" = @{
        Name = "JDCloud"
        BaseUrl = "https://modelservice.jdcloud.com/coding/anthropic"
        Timeout = "30000"
        Models = @("DeepSeek-V3.2", "GLM-5", "GLM-4.7", "MiniMax-M2.5", "Kimi-K2.5", "Kimi-K2-Turbo", "Qwen3-Coder")
        DefaultModel = "Kimi-K2.5"
        DefaultSmallModel = "MiniMax-M2.5"
        DefaultSubagent = "GLM-5"
    }
    "volc" = @{
        Name = "VolcEngine"
        BaseUrl = "https://ark.cn-beijing.volces.com/api/coding"
        Timeout = "30000"
        Models = @("qwen3.5-plus", "qwen3-max-2026-01-23", "qwen3-coder-plus", "glm-5", "kimi-k2.5", "MiniMax-M2.5")
        DefaultModel = "qwen3-max-2026-01-23"
        DefaultSmallModel = "glm-5"
        DefaultSubagent = "glm-5"
    }
    "aliyun" = @{
        Name = "Aliyun"
        BaseUrl = "https://coding.dashscope.aliyuncs.com/apps/anthropic"
        Timeout = "3000000"
        Models = @("qwen3.5-plus", "qwen3-max-2026-01-23", "qwen3-coder-plus", "glm-5", "kimi-k2.5", "MiniMax-M2.5")
        DefaultModel = "qwen3-max-2026-01-23"
        DefaultSmallModel = "glm-5"
        DefaultSubagent = "glm-5"
    }
}

function New-SettingsJson {
    param([string]$Path, [string]$BaseUrl, [string]$Timeout, [string]$DefaultModel, [string]$DefaultSmallModel, [string]$DefaultSubagent)

    $settings = @{
        env = @{
            "ANTHROPIC_SMALL_FAST_MODEL" = $DefaultSmallModel
            "ANTHROPIC_MODEL" = $DefaultModel
            "CLAUDE_CODE_SUBAGENT_MODEL" = $DefaultSubagent
            "ANTHROPIC_AUTH_TOKEN" = ""
            "ANTHROPIC_BASE_URL" = $BaseUrl
            "API_TIMEOUT_MS" = $Timeout
            "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC" = "1"
            "HTTP_PROXY" = "http://127.0.0.1:7897"
            "HTTPS_PROXY" = "http://127.0.0.1:7897"
        }
        permissions = @{
            allow = $StandardPermissions
            defaultMode = "bypassPermissions"
        }
        extraKnownMarketplaces = @{}
        effortLevel = "max"
        skipDangerousModePermissionPrompt = $true
        enabledPlugins = @{}
    }

    $json = $settings | ConvertTo-Json -Depth 10
    $utf8NoBom = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($Path, $json, $utf8NoBom)
}

function New-ModelPresetsJson {
    param([string]$Path, [string]$DefaultModel, [string]$DefaultSmallModel, [string]$DefaultSubagent)

    $presets = @{
        default = @{
            opus = $DefaultModel
            sonnet = $DefaultModel
            haiku = $DefaultSmallModel
            subagent = $DefaultSubagent
        }
    }

    $json = $presets | ConvertTo-Json -Depth 10
    $utf8NoBom = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($Path, $json, $utf8NoBom)
}

function New-UpdateModelsPs1 {
    param([string]$Path)

    $ps1Content = @'
param([string]$Opus, [string]$Haiku, [string]$Subagent)

$settingsFile = Join-Path $PSScriptRoot "settings.json"
if (Test-Path $settingsFile) {
    $content = Get-Content $settingsFile -Raw
    $content = $content -replace '"ANTHROPIC_MODEL":\s*"[^"]*"', "`"ANTHROPIC_MODEL`": `"$Opus`""
    $content = $content -replace '"ANTHROPIC_SMALL_FAST_MODEL":\s*"[^"]*"', "`"ANTHROPIC_SMALL_FAST_MODEL`": `"$Haiku`""
    $content = $content -replace '"CLAUDE_CODE_SUBAGENT_MODEL":\s*"[^"]*"', "`"CLAUDE_CODE_SUBAGENT_MODEL`": `"$Subagent`""
    $utf8NoBom = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($settingsFile, $content, $utf8NoBom)
}
'@

    $utf8NoBom = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($Path, $ps1Content, $utf8NoBom)
}

function New-LaunchBat {
    param([string]$BatPath, [string]$WorkPath, [string]$ApiName, [string[]]$Models)

    $sb = [System.Text.StringBuilder]::new()
    [void]$sb.AppendLine('@echo off')
    [void]$sb.AppendLine('chcp 65001 >nul')
    [void]$sb.AppendLine('setlocal enabledelayedexpansion')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine("set WORK_DIR=$WorkPath")
    [void]$sb.AppendLine('set PRESETS_FILE=%WORK_DIR%\.claude\model-presets.json')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('echo.')
    [void]$sb.AppendLine('echo ============================================================')
    [void]$sb.AppendLine("echo   Claude Code - $ApiName")
    [void]$sb.AppendLine('echo ============================================================')
    [void]$sb.AppendLine('echo.')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('set OPUS_MODEL=')
    [void]$sb.AppendLine('set HAIKU_MODEL=')
    [void]$sb.AppendLine('set SUBAGENT_MODEL=')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('if exist "%PRESETS_FILE%" (')
    [void]$sb.AppendLine('    for /f "tokens=*" %%i in (''powershell -Command "(Get-Content ''%PRESETS_FILE%'' | ConvertFrom-Json).default.opus"'') do set OPUS_MODEL=%%i')
    [void]$sb.AppendLine('    for /f "tokens=*" %%i in (''powershell -Command "(Get-Content ''%PRESETS_FILE%'' | ConvertFrom-Json).default.haiku"'') do set HAIKU_MODEL=%%i')
    [void]$sb.AppendLine('    for /f "tokens=*" %%i in (''powershell -Command "(Get-Content ''%PRESETS_FILE%'' | ConvertFrom-Json).default.subagent"'') do set SUBAGENT_MODEL=%%i')
    [void]$sb.AppendLine(')')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('echo Detected preset config:')
    [void]$sb.AppendLine('echo   Opus:     %OPUS_MODEL%')
    [void]$sb.AppendLine('echo   Haiku:    %HAIKU_MODEL%')
    [void]$sb.AppendLine('echo   Subagent: %SUBAGENT_MODEL%')
    [void]$sb.AppendLine('echo.')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('echo Available models:')
    foreach ($model in $Models) {
        [void]$sb.AppendLine("echo   $model")
    }
    [void]$sb.AppendLine('echo.')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('echo Select launch mode:')
    [void]$sb.AppendLine('echo   [1] Use preset config')
    [void]$sb.AppendLine('echo   [2] Manual select single model')
    [void]$sb.AppendLine('echo.')
    [void]$sb.AppendLine('set /p MODE_CHOICE="Enter option (1/2): "')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('if "%MODE_CHOICE%"=="1" goto launch')
    [void]$sb.AppendLine('if "%MODE_CHOICE%"=="2" goto manual')
    [void]$sb.AppendLine('goto launch')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine(':manual')
    [void]$sb.AppendLine('echo.')
    [void]$sb.AppendLine('set /p SELECTED_MODEL="Enter model name: "')
    [void]$sb.AppendLine('if not "%SELECTED_MODEL%"=="" (')
    [void]$sb.AppendLine('    set OPUS_MODEL=%SELECTED_MODEL%')
    [void]$sb.AppendLine('    set HAIKU_MODEL=%SELECTED_MODEL%')
    [void]$sb.AppendLine('    set SUBAGENT_MODEL=%SELECTED_MODEL%')
    [void]$sb.AppendLine('    echo Selected model: %SELECTED_MODEL%')
    [void]$sb.AppendLine(')')
    [void]$sb.AppendLine('goto launch')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine(':launch')
    [void]$sb.AppendLine('echo.')
    [void]$sb.AppendLine('echo ============================================================')
    [void]$sb.AppendLine('echo   Launch config')
    [void]$sb.AppendLine('echo ============================================================')
    [void]$sb.AppendLine('echo   Opus:     %OPUS_MODEL%')
    [void]$sb.AppendLine('echo   Haiku:    %HAIKU_MODEL%')
    [void]$sb.AppendLine('echo   Subagent: %SUBAGENT_MODEL%')
    [void]$sb.AppendLine('echo ============================================================')
    [void]$sb.AppendLine('echo.')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('set SETTINGS_FILE=%WORK_DIR%\.claude\settings.json')
    [void]$sb.AppendLine('if exist "%SETTINGS_FILE%" (')
    [void]$sb.AppendLine('    powershell -ExecutionPolicy Bypass -File "%WORK_DIR%\.claude\update-models.ps1" "%OPUS_MODEL%" "%HAIKU_MODEL%" "%SUBAGENT_MODEL%"')
    [void]$sb.AppendLine(')')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('cd /d "%WORK_DIR%"')
    [void]$sb.AppendLine('claude')

    $utf8NoBom = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($BatPath, $sb.ToString(), $utf8NoBom)
}

# Main
Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  Claude Code Multi-API Router Setup" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Target: $RootPath" -ForegroundColor Green
Write-Host ""

if (-not (Test-Path $RootPath)) {
    New-Item -Path $RootPath -ItemType Directory -Force | Out-Null
}

foreach ($apiKey in @("deepseek", "jdcloud", "volc", "aliyun")) {
    $config = $ApiConfigs[$apiKey]
    $folderName = "claude-$apiKey"
    $folderPath = Join-Path $RootPath $folderName
    $claudePath = Join-Path $folderPath ".claude"

    Write-Host "Processing $($config.Name)..." -ForegroundColor Yellow

    if (-not (Test-Path $claudePath)) {
        New-Item -Path $claudePath -ItemType Directory -Force | Out-Null
    }

    New-SettingsJson -Path (Join-Path $claudePath "settings.json") -BaseUrl $config.BaseUrl -Timeout $config.Timeout -DefaultModel $config.DefaultModel -DefaultSmallModel $config.DefaultSmallModel -DefaultSubagent $config.DefaultSubagent

    New-ModelPresetsJson -Path (Join-Path $claudePath "model-presets.json") -DefaultModel $config.DefaultModel -DefaultSmallModel $config.DefaultSmallModel -DefaultSubagent $config.DefaultSubagent

    New-UpdateModelsPs1 -Path (Join-Path $claudePath "update-models.ps1")

    New-LaunchBat -BatPath (Join-Path $DesktopPath "$folderName.bat") -WorkPath $folderPath -ApiName $config.Name -Models $config.Models

    Write-Host "  [OK] $folderName" -ForegroundColor Green
}

Write-Host ""
Write-Host "============================================================" -ForegroundColor Green
Write-Host "  Setup Complete!" -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Green
Write-Host ""
Write-Host "Script location:" -ForegroundColor Cyan
Write-Host "  $PSCommandPath" -ForegroundColor White
Write-Host ""
Write-Host "Desktop shortcuts created:" -ForegroundColor Cyan
Write-Host "  claude-deepseek.bat" -ForegroundColor White
Write-Host "  claude-jdcloud.bat" -ForegroundColor White
Write-Host "  claude-volc.bat" -ForegroundColor White
Write-Host "  claude-aliyun.bat" -ForegroundColor White
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "  1. Edit ANTHROPIC_AUTH_TOKEN in each settings.json:" -ForegroundColor White
Write-Host "     $RootPath\claude-deepseek\.claude\settings.json" -ForegroundColor Gray
Write-Host "     $RootPath\claude-jdcloud\.claude\settings.json" -ForegroundColor Gray
Write-Host "     $RootPath\claude-volc\.claude\settings.json" -ForegroundColor Gray
Write-Host "     $RootPath\claude-aliyun\.claude\settings.json" -ForegroundColor Gray
Write-Host ""
Write-Host "  2. Double-click desktop BAT file to launch Claude Code" -ForegroundColor White
Write-Host ""
Write-Host "Press any key to exit..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
