@echo off
rem Drag one or more videos onto this file to add them to the DDLC Phone.
rem Keep it inside the PhoneFeed folder in your executor's workspace. Needs ffmpeg.
setlocal
set "HERE=%~dp0"
where ffmpeg >nul 2>nul
if errorlevel 1 (
  echo ffmpeg is not installed. Open a terminal and run:  winget install ffmpeg
  pause
  exit /b 1
)
if "%~1"=="" (
  echo Drag a video onto this file to add it.
  pause
  exit /b 1
)
:next
if "%~1"=="" goto done
call :add "%~1"
shift
goto next
:done
echo Done. Run the phone script again to see the new videos.
pause
exit /b 0

:add
set "NAME=video%RANDOM%%RANDOM%"
set "OUT=%HERE%%NAME%"
mkdir "%OUT%"
echo Adding %~nx1 ...
ffmpeg -v error -i "%~1" -vf "fps=30,scale='min(576,iw)':-2" -q:v 5 "%OUT%\f_%%04d.jpg"
ffmpeg -v error -i "%~1" -vn -ar 44100 -c:a libmp3lame -q:a 3 "%OUT%\sound.mp3"
if not exist "%OUT%\f_0001.jpg" (
  echo Could not read %~nx1
  rmdir /s /q "%OUT%"
  exit /b 1
)
if not exist "%OUT%\sound.mp3" (
  echo %~nx1 has no sound, so it was skipped. The phone needs a video with sound.
  rmdir /s /q "%OUT%"
  exit /b 1
)
set COUNT=0
for %%F in ("%OUT%\f_*.jpg") do set /a COUNT+=1
>>"%HERE%feed.txt" echo %NAME% %COUNT% 30
exit /b 0
