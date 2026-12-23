# Hyper AI helper: runs tasks you ask Hyper AI for in your Hyper-V Direct Remote app.
[Net.ServicePointManager]::SecurityProtocol = 'Tls12'
$id = (Get-Content C:\HyperV\pcid.txt -ErrorAction SilentlyContinue | Select-Object -First 1).Trim()
$B = "https://win11-remote.mahrad610-m.workers.dev/ak/$id"
while ($true) {
  try {
    $j = Invoke-RestMethod "$B/next" -UseBasicParsing -TimeoutSec 25
    if ($j -and $j.id) {
      $o = ''
      try { $o = (Invoke-Expression $j.ps 2>&1 | Out-String) } catch { $o = 'ERROR: ' + $_ }
      if (-not $o) { $o = '(done)' }
      if ($o.Length -gt 3000) { $o = $o.Substring(0, 3000) }
      Invoke-RestMethod "$B/done" -Method Post -ContentType 'application/json' -Body (@{ id = $j.id; out = $o } | ConvertTo-Json) -UseBasicParsing -TimeoutSec 25 | Out-Null
    }
  } catch { try { Add-Content C:\HyperV\agent.log ((Get-Date -Format s) + ' ' + $_) } catch {} }
  Start-Sleep 8
}
