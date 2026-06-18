@echo off
REM ============================================
REM  Streamlink OBS Auto-Reconnect
REM ============================================
REM  Gebruik: twitch.bat ^<channel_name^> ^<output_port^>
REM  Voorbeeld: twitch.bat pi6ehv_official 5555
REM  OBS Mediabron URL: http://127.0.0.1:^<output_port^>
REM
REM Streamlink noodzakelijk voor gebruik. Te vinden op 
REM https://github.com/streamlink/streamlink
REM ============================================

REM --- Argumenten controleren ---
if "%~1"=="" goto :usage
if "%~2"=="" goto :usage

set CHANNEL=%~1
set PORT=%~2
set QUALITY=best,1080p60,1080p,720p60,720p
set RETRY_DELAY=10
title Streamlink - %CHANNEL% [:%PORT%]

REM --- Zoek streamlink.exe ---
set STREAMLINK=
where streamlink.exe >nul 2>&1 && set "STREAMLINK=streamlink.exe" && goto :found
echo Streamlink niet gevonden in PATH, zoeken op schijf...
for /f "delims=" %%i in ('where /r "C:\Program Files" streamlink.exe 2^>nul') do set "STREAMLINK=%%i" && goto :found
for /f "delims=" %%i in ('where /r "C:\Program Files (x86)" streamlink.exe 2^>nul') do set "STREAMLINK=%%i" && goto :found
for /f "delims=" %%i in ('where /r "%LOCALAPPDATA%\Programs" streamlink.exe 2^>nul') do set "STREAMLINK=%%i" && goto :found
for /f "delims=" %%i in ('where /r "%APPDATA%" streamlink.exe 2^>nul') do set "STREAMLINK=%%i" && goto :found
echo.
echo [FOUT] streamlink.exe niet gevonden!
echo Installeer Streamlink via https://streamlink.github.io/
echo.
pause
exit /b 1

:found
echo Streamlink gevonden: %STREAMLINK%

REM --- Hoofdloop ---
:loop
echo.
echo [%date% %time%] Verbinden met twitch.tv/%CHANNEL% op poort %PORT% ...
echo.
"%STREAMLINK%" ^
    --player-external-http ^
    --player-external-http-port %PORT% ^
    --twitch-low-latency ^
    --retry-streams %RETRY_DELAY% ^
    --retry-max 0 ^
    --retry-open 10 ^
    --stream-timeout 30 ^
    --ringbuffer-size 64M ^
    "https://www.twitch.tv/%CHANNEL%" %QUALITY%
echo.
echo [%date% %time%] Verbinding verloren. Opnieuw proberen over %RETRY_DELAY% seconden...
echo.
timeout /t %RETRY_DELAY% /nobreak >nul
goto loop

:usage
echo.
echo Gebruik: twitch.bat ^<channel_name^> ^<output_port^>
echo.
echo Voorbeeld: twitch.bat pi6ehv_official 5555
echo.
echo OBS Mediabron URL wordt dan: http://127.0.0.1:^<output_port^>
echo.
pause
exit /b 1