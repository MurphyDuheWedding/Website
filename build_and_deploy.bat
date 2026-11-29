@echo off
setlocal
cd /d "%~dp0"

echo Building Flutter website...
call flutter build web --release --base-href="/Website/"

if errorlevel 1 (
    echo ERROR: Flutter build failed.
    pause
    exit /b 1
)

echo Deploying build to docs directory...

if not exist "docs" mkdir "docs"

robocopy "build\web" "docs" /MIR /NFL /NDL /NJH /NJS /NP

if errorlevel 8 (
    echo ERROR: Failed to copy website files.
    pause
    exit /b 1
)

echo.> "docs\.nojekyll"

echo.
echo ========================================
echo Website build completed successfully!
echo Output directory: docs/
echo Ready for GitHub Pages deployment.
echo ========================================

pause
exit /b 0