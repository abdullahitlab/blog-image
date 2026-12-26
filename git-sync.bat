@echo off
cd /d "%~dp0"
if exist ".git\rebase-merge" goto fail

git add . || goto fail
git diff --cached --quiet
if errorlevel 1 (git commit -m "Auto update %date% %time%" || goto fail)
git pull --rebase || goto fail

rem Remember where GitHub is before pushing
set "OLD="
for /f %%i in ('git rev-parse "@{u}"') do set "OLD=%%i"
if not defined OLD goto fail

git push || goto fail

del "%TEMP%\github-links.txt" 2>nul
echo.
echo Pushed successfully. Links to the latest files:
powershell -NoProfile -Command "[Console]::OutputEncoding=[Text.Encoding]::UTF8; $r=(git remote get-url origin) -replace '^(git@github\.com:|ssh://git@github\.com/)','https://github.com/' -replace '\.git/?$',''; $b=git branch --show-current; git -c core.quotepath=false diff --name-only --diff-filter=d $env:OLD HEAD | ForEach-Object { $p=($_.Split('/') | ForEach-Object { [uri]::EscapeDataString($_) }) -join '/'; \"$r/blob/$b/$p\" } | Tee-Object -FilePath \"$env:TEMP\github-links.txt\""

if exist "%TEMP%\github-links.txt" (start "" notepad "%TEMP%\github-links.txt") else (echo No new or modified files in this push.)
pause
exit /b

:fail
echo Something went wrong. Read the message above.
pause
exit /b 1