@echo off
setlocal
set "WINDBELL_EXE=%~dp0Windbell-v22.exe"
if not exist "%WINDBELL_EXE%" set "WINDBELL_EXE=%~dp0..\Play\Windbell-v22.exe"
if not exist "%WINDBELL_EXE%" (
  echo Missing Windbell-v22.exe. Extract the full ZIP first.
  pause
  exit /b 1
)
set "WINDBELL_BEHIND_PROXY="
powershell.exe -NoLogo -NoProfile -Command ^
  "$ErrorActionPreference='Stop'; $listener=[Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback,0); $conn=$null; $p=$null;" ^
  "try { $listener.Start(); $port=$listener.LocalEndpoint.Port; $p=Start-Process -FilePath $env:WINDBELL_EXE -ArgumentList '--headless','--','--arena-server','--console-port',$port -WindowStyle Hidden -PassThru; $timer=[Diagnostics.Stopwatch]::StartNew();" ^
  "while (-not $listener.Pending()) { if ($p.HasExited -or $timer.Elapsed.TotalSeconds -gt 25) { throw 'Server did not start. Check the EXE and port 7900.' }; Start-Sleep -Milliseconds 100 };" ^
  "$conn=$listener.AcceptTcpClient(); $listener.Stop(); $stream=$conn.GetStream(); $stream.ReadTimeout=10000; $ready=$stream.ReadByte(); if ($ready -notin 1,2) { throw 'Server unavailable. Check port 7900.' };" ^
  "if ($ready -eq 2) { Write-Host 'Ranked play unavailable. Check the season ledger.' -ForegroundColor Yellow }; Write-Host 'Windbell Arena    ws://127.0.0.1:7900/arena'; Write-Host 'Loopback only. For two windows, choose local seat 1 and local seat 2.';" ^
  "Write-Host 'Press ENTER to stop the server'; $null=[Console]::ReadLine(); $stream.WriteByte(0) } finally { if ($conn) { $conn.Close() }; $listener.Stop(); if ($p) { $null=$p.WaitForExit(5000) } }"
if errorlevel 1 (
  pause
  exit /b 1
)
