@echo off
setlocal
pushd "%~dp0" || exit /b 1
python -B -X utf8 tools\release.py check --with-guides %*
set "rc=%errorlevel%"
popd
if "%~1"=="" pause
exit /b %rc%
