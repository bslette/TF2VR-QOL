@echo off
setlocal enabledelayedexpansion

set "GAME_DIR=%~1"
if not defined GAME_DIR (
    echo error: GAME_DIR argument is required
    exit /b 1
)

set "WAIT_SECS=%TF2VR_EA_WAIT%"
if not defined WAIT_SECS set "WAIT_SECS=25"
set /a PING_COUNT=WAIT_SECS+1

set "EA_PATH="
for /f "tokens=2,*" %%A in ('reg query "HKLM\SOFTWARE\WOW6432Node\Origin" /v ClientPath 2^>nul ^| findstr /i "ClientPath"') do (
    set "EA_PATH=%%B"
)

if not defined EA_PATH (
    for /d %%D in ("C:\Program Files\Electronic Arts\EA Desktop\*") do (
        if exist "%%~D\EA Desktop\EADesktop.exe" (
            set "EA_PATH=%%~D\EA Desktop\EADesktop.exe"
        )
    )
)

if defined EA_PATH (
    if exist "%EA_PATH%" (
        echo Starting EA App: "%EA_PATH%"
        start "" "%EA_PATH%"
        ping -n %PING_COUNT% 127.0.0.1 >nul
    )
)

cd /d "%GAME_DIR%"
"%GAME_DIR%\Titanfall2VRLauncher.exe" -noOriginStartup -profile=TF2VR -novid -nominidumps -windowed -w 1280 -h 720 +ns_has_agreed_to_send_token 2 +ns_masterserver_hostname http://127.0.0.1:9 +ns_report_server_to_masterserver 0 +sp_not_focus_pause 0 +not_focus_sleep 0 +sound_without_focus 1 +hud_setting_adsDof 0 +dof_enable 0 +mat_letterbox_aspect_threshold 0 +dvs_enable 0 +mat_viewportscale 1 +mat_vsync_mode 0 +fps_max 0 +fps_max_use_refresh 0
