@echo off
rem live-photo-fix.bat - Windows version
rem Converts Live Photo exported videos (UUID-named MOVs) in this folder
rem and subfolders to constant-frame-rate MP4 for CapCut.
rem Requires ffmpeg on PATH:  winget install Gyan.FFmpeg
setlocal enabledelayedexpansion

where ffmpeg >nul 2>nul
if errorlevel 1 (
  echo ffmpeg not found. Install it: winget install Gyan.FFmpeg
  pause
  exit /b 1
)

for /r %%F in (*.mov) do (
  set "name=%%~nxF"
  echo !name! | findstr /R "^[0-9A-Fa-f]*-[0-9A-Fa-f]*-[0-9A-Fa-f]*-[0-9A-Fa-f]*-" >nul
  if not errorlevel 1 (
    set "out=%%~dpnF.mp4"
    if exist "!out!" (
      echo Skipping, MP4 exists: !name!
    ) else (
      echo Converting: !name!
      ffmpeg -nostdin -y -loglevel error -i "%%F" -vf fps=30 -c:v libx264 -crf 18 -preset medium -c:a aac -ar 48000 "!out!"
      if not errorlevel 1 (
        for %%S in ("!out!") do if %%~zS GTR 0 (
          del "%%F"
          echo   done, original MOV deleted
        )
      ) else (
        echo   FAILED, original kept: !name!
        if exist "!out!" del "!out!"
      )
    )
  ) else (
    echo Skipping ^(normal video^): !name!
  )
)

echo.
echo Done.
pause
