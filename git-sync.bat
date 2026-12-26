@echo off
cd /d "%~dp0"
if exist ".git\rebase-merge" goto fail

git add . || goto fail
git diff --cached --quiet
if errorlevel 1 (git commit -m "Auto update %date% %time%" || goto fail)
git pull --rebase || goto fail
git push || goto fail

echo.
echo Pushed successfully. File links:
powershell -NoProfile -Command "[Console]::OutputEncoding=[Text.Encoding]::UTF8; $r=(git remote get-url origin) -replace '^(git@github\.com:|ssh://git@github\.com/)','https://github.com/' -replace '\.git/?$',''; $b=git branch --show-current; git -c core.quotepath=false ls-files | ForEach-Object { $p=($_.Split('/') | ForEach-Object { [uri]::EscapeDataString($_) }) -join '/'; \"$r/blob/$b/$p\" } | Tee-Object -FilePath \"$env:TEMP\github-links.txt\""
start "" notepad "%TEMP%\github-links.txt"
pause
exit /b

:fail
echo Something went wrong. Read the message above.
pause
exit /b 1