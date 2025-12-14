param(
  [int]$Port = 3000,
  [int]$TimeoutSec = 30
)

Write-Host "Starting RPM proxy server on port $Port..."

$startInfo = {
    Start-Process -FilePath "cmd.exe" -ArgumentList "/c", "set PORT=$Port && npm start --prefix server" -NoNewWindow -PassThru
}

$proc = & $startInfo
if (-not $proc) {
    Write-Error "Failed to start server process"
    exit 2
}

Write-Host "Waiting for server to become healthy (timeout ${TimeoutSec}s)..."
$healthy = $false
for ($i = 0; $i -lt $TimeoutSec; $i++) {
    try {
        $resp = Invoke-WebRequest -Uri "http://localhost:$Port/" -UseBasicParsing -TimeoutSec 2
        if ($resp.StatusCode -eq 200) { $healthy = $true; break }
    } catch {
        Start-Sleep -Seconds 1
    }
}

if (-not $healthy) {
    Write-Error "Server did not become healthy within $TimeoutSec seconds"
    try { $proc.Kill() } catch {}
    exit 3
}

Write-Host "Server healthy; running integration test..."

$env:RUN_RPM_PROXY_INTEGRATION = "1"

& flutter test test/avatar_service_integration_test.dart
$exitCode = $LASTEXITCODE

Write-Host "Integration test exited with code $exitCode"

Write-Host "Shutting down server..."
try { $proc.Kill() } catch {}

exit $exitCode
