@echo off
cd /d "%~dp0"
if exist ".git\rebase-merge" goto fail

git add . || goto fail
git diff --cached --quiet
if errorlevel 1 (git commit -m "Auto update %date% %time%" || goto fail)
git pull --rebase || goto fail
git push || goto fail

echo Done!
pause
exit /b

:fail
echo Something went wrong. Read the message above.
pause
exit /b 1