@echo off
chcp 65001 >nul
cd /d D:\blog

git add .
git commit -m "update notes" >nul 2>&1

echo.
echo  ============================================
echo   Pushing to GitHub...
echo  ============================================
echo.

git push
if not errorlevel 1 goto ok

echo.
echo   Proxy failed, retrying with direct connection...
git -c http.proxy= -c https.proxy= push
if not errorlevel 1 goto ok

echo.
echo   ============================================
echo    FAILED - could not reach GitHub
echo.
echo    1. Open Clash (your proxy)
echo    2. Double-click this file again
echo   ============================================
pause
exit /b 1

:ok
echo.
echo   ============================================
echo    DONE - wait 1-2 minutes, then refresh:
echo    https://cherish-lyy.github.io
echo   ============================================
pause