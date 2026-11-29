@echo off
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0"
set "BASE_HREF=/Website/"
set "BUILD_ID="
where flutter >nul 2>&1 || goto :fail
where git >nul 2>&1 || goto :fail
if not exist pubspec.yaml goto :fail
git rev-parse --is-inside-work-tree >nul 2>&1 || goto :fail
for /f "delims=" %%B in ('git branch --show-current') do set "BRANCH=%%B"
if not defined BRANCH goto :fail
git remote get-url origin >nul 2>&1 || goto :fail
for /f %%V in ('powershell -NoProfile -Command "[DateTime]::UtcNow.ToString('yyyyMMddHHmmssfff')"') do set "BUILD_ID=%%V"
if not defined BUILD_ID goto :fail
set "FLAGS="
set "HASH_MODE=legacy"
call flutter build web --help --verbose > "%TEMP%\flutter-web-%BUILD_ID%.txt" 2>&1
if errorlevel 1 goto :fail
findstr /c:"web-content-hash" "%TEMP%\flutter-web-%BUILD_ID%.txt" >nul
if not errorlevel 1 (
  set "FLAGS=--web-content-hash"
  set "HASH_MODE=content-hash"
)
findstr /c:"pwa-strategy" "%TEMP%\flutter-web-%BUILD_ID%.txt" >nul
if not errorlevel 1 if "%HASH_MODE%"=="legacy" set "FLAGS=--pwa-strategy=none"
del "%TEMP%\flutter-web-%BUILD_ID%.txt"
echo Building release %BUILD_ID%...
call flutter build web --release --base-href="%BASE_HREF%" %FLAGS% --dart-define=BUILD_VERSION=%BUILD_ID%
if errorlevel 1 goto :fail
if not exist "build\web\index.html" goto :fail
if not exist "build\web\flutter_bootstrap.js" goto :fail
rem Execute embedded PowerShell to patch generated files only.
set "DEPLOY_SCRIPT=%~f0"
powershell -NoProfile -Command "$raw=[IO.File]::ReadAllText($env:DEPLOY_SCRIPT); $marker='# POWERSHELL'+'_PAYLOAD'; & ([scriptblock]::Create($raw.Substring($raw.IndexOf($marker)+$marker.Length)))"
if errorlevel 1 goto :fail
if not exist docs mkdir docs
robocopy "build\web" "docs" /MIR /R:2 /W:1 /XF CNAME /NFL /NDL /NJH /NJS /NP
if errorlevel 8 goto :fail
git add -A -- docs build_website.bat pubspec.yaml
if errorlevel 1 goto :fail
if exist pubspec.lock git add -- pubspec.lock
if errorlevel 1 goto :fail
rem Commit only deployment-related paths, leaving unrelated staged changes alone.
set "PATHS=docs build_website.bat pubspec.yaml"
if exist pubspec.lock set "PATHS=%PATHS% pubspec.lock"
git commit -m "Deploy website %BUILD_ID%" -- %PATHS%
if errorlevel 1 goto :fail
git push origin "HEAD:refs/heads/%BRANCH%"
if errorlevel 1 goto :fail
echo Deployment pushed successfully to origin/%BRANCH%.
echo GitHub Pages will publish according to its configured source.
pause
exit /b 0
:fail
echo ERROR: Deployment stopped. Review the output above.
pause
exit /b 1
# POWERSHELL_PAYLOAD
$ErrorActionPreference = 'Stop'
$root = Join-Path (Get-Location) 'build/web'
$v = $env:BUILD_ID
$utf8 = New-Object System.Text.UTF8Encoding($false)
function Write-Utf8($path, $value) { [IO.File]::WriteAllText($path, $value, $utf8) }
$htmlPath = Join-Path $root 'index.html'
$bootPath = Join-Path $root 'flutter_bootstrap.js'
$html = [IO.File]::ReadAllText($htmlPath)
$boot = [IO.File]::ReadAllText($bootPath)
if ($html -notmatch 'flutter_bootstrap\.js["'']') { throw 'Expected standard Flutter bootstrap script in index.html.' }
$html = $html.Replace('flutter_bootstrap.js"', "flutter_bootstrap.js?v=$v`"").Replace("flutter_bootstrap.js'", "flutter_bootstrap.js?v=$v'")
if ($env:HASH_MODE -eq 'legacy') {
    if ($boot -notmatch 'main\.dart\.js') { throw 'Legacy bootstrap entrypoint not found.' }
    $boot = $boot.Replace('main.dart.js', "main.dart.js?v=$v")
}
Write-Utf8 $htmlPath $html
Write-Utf8 $bootPath $boot
# Retire legacy Flutter worker without affecting other GitHub Pages projects.
$worker = @'
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    await self.clients.claim();
    await self.registration.unregister();
  })());
});
'@
Write-Utf8 (Join-Path $root 'flutter_service_worker.js') $worker
Write-Utf8 (Join-Path $root '.nojekyll') ''
$metadata = @{ build = $v; builtAt = [DateTime]::UtcNow.ToString('o'); cacheMode = $env:HASH_MODE } | ConvertTo-Json
Write-Utf8 (Join-Path $root 'deployment.json') $metadata
